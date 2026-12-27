// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:analyzer_testing/package_config_file_builder.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'context_collection_resolution.dart';
import 'node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(MetadataResolutionTest);
    defineReflectiveTests(MetadataResolutionTest_AnonymousMethodsExperiment);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class MetadataResolutionTest extends PubPackageResolutionTest {
  test_annotationOnTypeArgument_sharedCloser_inAnnotation() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
@a<@b<int>>
// [diag.undefinedUnqualifiedNameReadNotFoundConstant][column 2][length 1] Undefined name 'a'.
// ^^^^^^^
// [diag.annotationOnTypeArgument] Type arguments can't have annotations because they aren't declarations.
//        ^
// [diag.expectedTypeName] Expected a type name.
// [diag.annotationWithTypeArgumentsUninstantiated] An annotation with type arguments must be followed by an argument list.
class C {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: FunctionInstantiation
    operand: UnqualifiedNameExpression
      name: a
      resolution: InvalidNamedReadResolution
        recoveryElement: <null>
      staticType: InvalidType
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: <empty> <synthetic>
          element: <null>
          type: InvalidType
      rightBracket: >
    staticType: InvalidType
  name: SimpleIdentifier
    token: a
    element: <null>
    staticType: null
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: <empty> <synthetic>
        element: <null>
        type: InvalidType
    rightBracket: >
  element: <null>
''');
  }

  test_annotationOnTypeArgument_sharedCloser_inConstantInitializer() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const x = null as List<@a<int>>;
//        ^^^^^^^^^^^^^^^^^^^^^
// [diag.constEvalThrowsException] Evaluation of this constant expression throws an exception.
// [diag.castFromNullAlwaysFails] This cast always throws an exception because the expression always evaluates to 'null'.
//                     ^^^^^^^
// [diag.annotationOnTypeArgument] Type arguments can't have annotations because they aren't declarations.
//                            ^
// [diag.expectedTypeName] Expected a type name.
''');

    var node = result.findNode.singleAsExpression;
    assertResolvedNodeText(node, r'''
AsExpression
  expression2: NullLiteral
    literal: null
    staticType: Null
  asOperator: as
  type: NamedType
    name: List
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: <empty> <synthetic>
          element: <null>
          type: InvalidType
      rightBracket: >
    element: dart:core::@class::List
    type: List<InvalidType>
  staticType: List<InvalidType>
''');
  }

  test_at_genericFunctionType_formalParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const a = 42;
List<void Function(@a int b)> f() => [];
''');

    var node = result.findNode.annotation('@a');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: UnqualifiedNameExpression
    name: a
    resolution: GetterInvocationResolution
      element: <testLibrary>::@getter::a
      type: int
    staticType: int
  name: SimpleIdentifier
    token: a
    element: <testLibrary>::@getter::a
    staticType: null
  element: <testLibrary>::@getter::a
''');
    _assertAnnotationValueText(node, '''
int 42
  variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_extension_constructor_generic_named_inferTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  final T f;
  const A(this.f);
}

extension E<T> on A<T> {
  const factory named(T f) = A<T>;
}

@E.named(0)
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: E
        element: <testLibrary>::@extension::E
        type: A<int>
      selector: ConstructorSelector
        period: .
        name2: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 0
          correspondingParameter: SubstitutedFormalParameterElementImpl
            baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: A<int>
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: <testLibrary>::@extension::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@extension::E::@constructor::named
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
A<int>
  f: int 0
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: int}
    positionalArguments
      0: int 0
''');
  }

  test_extension_constructor_generic_named_withTypeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  final T f;
  const A(this.f);
}

extension E<T> on A<T> {
  const factory named(T f) = A<T>;
}

@E<num>.named(0)
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: E
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: num
              element: dart:core::@class::num
              type: num
          rightBracket: >
        element: <testLibrary>::@extension::E
        type: A<num>
      selector: ConstructorSelector
        period: .
        name2: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@extension::E::@constructor::named
        substitution: {T: num}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 0
          correspondingParameter: SubstitutedFormalParameterElementImpl
            baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::f
            substitution: {T: num}
          staticType: int
      rightParenthesis: )
    staticType: A<num>
  name: SimpleIdentifier
    token: E
    element: <testLibrary>::@extension::E
    staticType: null
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: num
        element: dart:core::@class::num
        type: num
    rightBracket: >
  period: .
  constructorName: SimpleIdentifier
    token: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: num}
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@extension::E::@constructor::named::@formalParameter::f
          substitution: {T: num}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@extension::E::@constructor::named
    substitution: {T: num}
''');
    _assertAnnotationValueText(node, r'''
A<num>
  f: int 0
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@extension::E::@constructor::named
      substitution: {T: num}
    positionalArguments
      0: int 0
''');
  }

  test_extension_constructor_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A();
}

extension E on A {
  const factory named() = A;
}

@E.named()
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: E
        element: <testLibrary>::@extension::E
        type: A
      selector: ConstructorSelector
        period: .
        name2: named
      element: <testLibrary>::@extension::E::@constructor::named
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    staticType: A
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: <testLibrary>::@extension::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <testLibrary>::@extension::E::@constructor::named
''');
  }

  test_extension_constructor_named_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  const A();
}

extension E on A {
  const factory named() = A;
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

@prefix.E.named()
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        importPrefix: ImportPrefixReference
          name: prefix
          period: .
          element: <testLibraryFragment>::@prefix::prefix
        name: E
        element: package:test/a.dart::@extension::E
        type: A
      selector: ConstructorSelector
        period: .
        name2: named
      element: package:test/a.dart::@extension::E::@constructor::named
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    staticType: A
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: prefix
      element: <testLibraryFragment>::@prefix::prefix
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: E
      element: package:test/a.dart::@extension::E
      staticType: null
    element: package:test/a.dart::@extension::E
    staticType: null
  period: .
  constructorName: SimpleIdentifier
    token: named
    element: package:test/a.dart::@extension::E::@constructor::named
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: package:test/a.dart::@extension::E::@constructor::named
''');
    _assertAnnotationValueText(node, r'''
A
  constructorInvocation
    constructor: package:test/a.dart::@extension::E::@constructor::named
''');
  }

  test_extension_constructor_unnamedViaNew() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A();
}

extension E on A {
  const factory () = A;
}

@E.new()
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: E
        element: <testLibrary>::@extension::E
        type: A
      selector: ConstructorSelector
        period: .
        name2: new
      element: <testLibrary>::@extension::E::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    staticType: A
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: <testLibrary>::@extension::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: new
      element: <testLibrary>::@extension::E::@constructor::new
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::new
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <testLibrary>::@extension::E::@constructor::new
''');
    _assertAnnotationValueText(node, r'''
A
  constructorInvocation
    constructor: <testLibrary>::@extension::E::@constructor::new
''');
  }

  test_location_class_classDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const foo = 42;

@foo
class A {}
''');

    _assertAtFoo42(result);
  }

  test_location_class_constructor_formalParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const foo = 42;

class A {
  A.named(@foo int a);
}
''');

    _assertAtFoo42(result);
  }

  test_location_class_constructorDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const foo = 42;

class A {
  @foo
  A.named();
}
''');

    _assertAtFoo42(result);
  }

  test_location_class_fieldDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const foo = 42;

class A {
  @foo
  final bar = 0;
}
''');

    _assertAtFoo42(result);
  }

  test_location_enumConstant() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  @v
  v;
}
''');

    var node = result.findNode.annotation('@v');
    assertResolvedNodeText(node, '''
Annotation
  atSign: @
  expression: UnqualifiedNameExpression
    name: v
    resolution: GetterInvocationResolution
      element: <testLibrary>::@enum::E::@getter::v
      type: E
    staticType: E
  name: SimpleIdentifier
    token: v
    element: <testLibrary>::@enum::E::@getter::v
    staticType: null
  element: <testLibrary>::@enum::E::@getter::v
''');

    _assertAnnotationValueText(node, '''
E
  _name: String v
  index: int 0
  constructorInvocation
    constructor: <testLibrary>::@enum::E::@constructor::new
  variable: <testLibrary>::@enum::E::@field::v
''');
  }

  test_location_extensionType_representation() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const foo = 42;

extension type A(@foo int it) {}
''');

    _assertAtFoo42(result);
  }

  test_location_fieldFormal() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  final Object f;
  const A(this.f);
}

class B {
  final int f;
  B({@A( A(0) ) required this.f});
}
''');
    var node = result.findNode.annotation('@A');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A
      element: <testLibrary>::@class::A::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        TypeQualifiedConstructorInvocation
          constructorReference: ConstructorReference2
            qualifier: ConstructorQualifier
              name: A
              element: <testLibrary>::@class::A
              type: A
            element: <testLibrary>::@class::A::@constructor::new
          argumentList: ArgumentList
            leftParenthesis: (
            arguments2
              IntegerLiteral
                literal: 0
                correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
                staticType: int
            rightParenthesis: )
          correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
          staticType: A
      arguments(v1)
        InstanceCreationExpression
          constructorName: ConstructorName
            type: NamedType
              name: A
              element: <testLibrary>::@class::A
              type: A
            element: <testLibrary>::@class::A::@constructor::new
          argumentList: ArgumentList
            leftParenthesis: (
            arguments
              IntegerLiteral
                literal: 0
                correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
                staticType: int
            rightParenthesis: )
          correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
          staticType: A
      rightParenthesis: )
    staticType: A
  name: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      InstanceCreationExpression
        constructorName: ConstructorName
          type: NamedType
            name: A
            element: <testLibrary>::@class::A
            type: A
          element: <testLibrary>::@class::A::@constructor::new
        argumentList: ArgumentList
          leftParenthesis: (
          arguments
            IntegerLiteral
              literal: 0
              correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
              staticType: int
          rightParenthesis: )
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
        staticType: A
    rightParenthesis: )
  element: <testLibrary>::@class::A::@constructor::new
''');
    _assertAnnotationValueText(node, r'''
A
  f: A
    f: int 0
    constructorInvocation
      constructor: <testLibrary>::@class::A::@constructor::new
      positionalArguments
        0: int 0
  constructorInvocation
    constructor: <testLibrary>::@class::A::@constructor::new
    positionalArguments
      0: A
        f: int 0
        constructorInvocation
          constructor: <testLibrary>::@class::A::@constructor::new
          positionalArguments
            0: int 0
''');
  }

  test_location_forEach_declaredIdentifier() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const foo = 42;
void f(List<int> list) {
  for (@foo var x in list) {
    x;
  }
}
''');

    _assertAtFoo42(result);
  }

  test_location_forEachPartsWithDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const foo = 42;
void f() {
  for (@foo var x = 0;;) {
    x;
    break;
  }
}
''');

    _assertAtFoo42(result);
  }

  test_location_libraryDirective() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
@foo
library my;
const foo = 42;
''');

    _assertAtFoo42(result);
  }

  test_location_libraryExportDirective() async {
    newFile('$testPackageLibPath/a.dart', '');

    var result = await resolveTestCodeWithDiagnostics(r'''
@foo
export 'a.dart';
const foo = 42;
''');

    _assertAtFoo42(result);
  }

  test_location_libraryImportDirective() async {
    newFile('$testPackageLibPath/a.dart', '');

    var result = await resolveTestCodeWithDiagnostics(r'''
@foo
import 'a.dart'; // ignore:unused_import
const foo = 42;
''');

    _assertAtFoo42(result);
  }

  test_location_localVariable() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  final int a;
  const A(this.a);
}

void f() {
  @A(3)
  int? x;
  print(x);
}
''');

    var node = result.findNode.annotation('@A');
    assertResolvedNodeText(node, '''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A
      element: <testLibrary>::@class::A::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 3
          correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
          staticType: int
      rightParenthesis: )
    staticType: A
  name: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 3
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@class::A::@constructor::new
''');

    var localVariable = result.findElement.localVar('x');
    var annotationOnElement = localVariable.metadata.annotations.first;
    _assertElementAnnotationValueText(annotationOnElement, '''
A
  a: int 3
  constructorInvocation
    constructor: <testLibrary>::@class::A::@constructor::new
    positionalArguments
      0: int 3
''');
  }

  test_location_localVariableDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const foo = 42;
void f() {
  @foo
  var x;
  x;
}
''');

    _assertAtFoo42(result);
  }

  test_location_methodDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const foo = 42;

class A {
  @foo
  void bar() {}
}
''');

    _assertAtFoo42(result);
  }

  test_location_partDirective() async {
    newFile('$testPackageLibPath/a.dart', r'''
part of 'test.dart';
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
@foo
part 'a.dart';
const foo = 42;
''');

    _assertAtFoo42(result);
  }

  test_location_partDirective_fileDoesNotExist() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
@foo
part 'a.dart';
//   ^^^^^^^^
// [diag.uriDoesNotExist] Target of URI doesn't exist: 'package:test/a.dart'.
const foo = 42;
''');

    _assertAtFoo42(result);
  }

  test_location_partOfDirective() async {
    var a = getFile('$testPackageLibPath/a.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
part 'a.dart';
const foo = 42;
''',
      a: r'''
@foo
part of 'test.dart';
''',
    });
    var result = results[a]!;

    _assertAtFoo42(result);
  }

  test_location_recordTypeAnnotation_named() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  final int f;
  const A(this.f);
}

({@A(0) int f1, String f2}) f() => throw 0;
''');
    var node = result.findNode.annotation('@A');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A
      element: <testLibrary>::@class::A::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 0
          correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
          staticType: int
      rightParenthesis: )
    staticType: A
  name: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@class::A::@constructor::new
''');
    _assertAnnotationValueText(node, r'''
A
  f: int 0
  constructorInvocation
    constructor: <testLibrary>::@class::A::@constructor::new
    positionalArguments
      0: int 0
''');
  }

  test_location_recordTypeAnnotation_positional() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  final int f;
  const A(this.f);
}

(int, @A(0) String) f() => throw 0;
''');
    var node = result.findNode.annotation('@A');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A
      element: <testLibrary>::@class::A::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 0
          correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
          staticType: int
      rightParenthesis: )
    staticType: A
  name: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@class::A::@constructor::new
''');
    _assertAnnotationValueText(node, r'''
A
  f: int 0
  constructorInvocation
    constructor: <testLibrary>::@class::A::@constructor::new
    positionalArguments
      0: int 0
''');
  }

  test_location_topLevelFunctionDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const foo = 42;

@foo
void bar() {}
''');

    _assertAtFoo42(result);
  }

  test_location_topLevelVariableDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const foo = 42;

@foo
final bar = 0;
''');

    _assertAtFoo42(result);
  }

  test_onDeclaration_extensionConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A._();
}

class B implements A {
  const B();
}

extension E on A {
  const factory named() = B;
}

@A.named()
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A
      selector: ConstructorSelector
        period: .
        name2: named
      element: <testLibrary>::@extension::E::@constructor::named
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    staticType: A
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: named
      element: <testLibrary>::@extension::E::@constructor::named
      staticType: null
    element: <testLibrary>::@extension::E::@constructor::named
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <testLibrary>::@extension::E::@constructor::named
''');
  }

  test_value_class_inference_namedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  final int f;
  const A.named(this.f);
}

@A.named(42)
void f() {}
''');

    var node = result.findNode.annotation('@A');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A
      selector: ConstructorSelector
        period: .
        name2: named
      element: <testLibrary>::@class::A::@constructor::named
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
          staticType: int
      rightParenthesis: )
    staticType: A
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: named
      element: <testLibrary>::@class::A::@constructor::named
      staticType: null
    element: <testLibrary>::@class::A::@constructor::named
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@class::A::@constructor::named
''');
    _assertAnnotationValueText(node, '''
A
  f: int 42
  constructorInvocation
    constructor: <testLibrary>::@class::A::@constructor::named
    positionalArguments
      0: int 42
''');
  }

  test_value_class_namedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
 class A {
  final int f;
  const A.named(this.f);
}

@A.named(42)
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A
      selector: ConstructorSelector
        period: .
        name2: named
      element: <testLibrary>::@class::A::@constructor::named
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
          staticType: int
      rightParenthesis: )
    staticType: A
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: named
      element: <testLibrary>::@class::A::@constructor::named
      staticType: null
    element: <testLibrary>::@class::A::@constructor::named
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@class::A::@constructor::named
''');

    _assertAnnotationValueText(node, r'''
A
  f: int 42
  constructorInvocation
    constructor: <testLibrary>::@class::A::@constructor::named
    positionalArguments
      0: int 42
''');
  }

  test_value_class_namedConstructor_unresolved_hasFormalParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A();
}

void f(int named) {
  @A.named(42)
//   ^^^^^
// [diag.constWithUndefinedConstructor] The class 'A' doesn't have a constant constructor 'named'.
  int x = 0;
//    ^
// [diag.unusedLocalVariable] The value of the local variable 'x' isn't used.
}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A
      selector: ConstructorSelector
        period: .
        name2: named
      element: <null>
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: <null>
          staticType: int
      rightParenthesis: )
    staticType: A
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: named
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: <null>
        staticType: int
    rightParenthesis: )
  element: <null>
''');
  }

  test_value_class_staticConstField() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  static const int foo = 42;
}

@A.foo
void f() {}
''');

    var node = result.findNode.annotation('@A');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: ReceiverPropertyExtraction
    receiver: StaticQualifier
      name: A
      element: <testLibrary>::@class::A
    operator: .
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::A::@getter::foo
      type: int
    staticType: int
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@getter::foo
      staticType: null
    element: <testLibrary>::@class::A::@getter::foo
    staticType: null
  element: <testLibrary>::@class::A::@getter::foo
''');
    _assertAnnotationValueText(node, '''
int 42
  variable: <testLibrary>::@class::A::@field::foo
''');
  }

  test_value_class_unnamedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  final int f;
  const A(this.f);
}

@A(42)
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A
      element: <testLibrary>::@class::A::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
          staticType: int
      rightParenthesis: )
    staticType: A
  name: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@class::A::@constructor::new
''');

    _assertAnnotationValueText(node, r'''
A
  f: int 42
  constructorInvocation
    constructor: <testLibrary>::@class::A::@constructor::new
    positionalArguments
      0: int 42
''');
  }

  test_value_class_unnamedConstructor_nonConstantArgument() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
var x = 0;

class A {
  const A(Object? a);
}

@A(x)
// ^
// [diag.constWithNonConstantArgument] Arguments of a constant creation must be constant expressions.
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A
      element: <testLibrary>::@class::A::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        UnqualifiedNameExpression
          name: x
          resolution: GetterInvocationResolution
            element: <testLibrary>::@getter::x
            type: int
          correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
          staticType: int
      arguments(v1)
        SimpleIdentifier
          token: x
          correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
          element: <testLibrary>::@getter::x
          staticType: int
      rightParenthesis: )
    staticType: A
  name: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: x
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
        element: <testLibrary>::@getter::x
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@class::A::@constructor::new
''');

    _assertAnnotationValueText(node, r'''
<null>
''');
    expect(
      node.elementAnnotation!.constantEvaluationErrors!.map(
        (e) => e.diagnosticCode,
      ),
      [diag.constWithNonConstantArgument],
    );
  }

  test_value_class_unnamedConstructor_undefinedNameArgument() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  final int a;
  final int b;
  const A(this.a, this.b);
}

@A(undefined, 0)
// ^^^^^^^^^
// [diag.undefinedUnqualifiedNameReadNotFoundConstant] Undefined name 'undefined'.
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A
      element: <testLibrary>::@class::A::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        UnqualifiedNameExpression
          name: undefined
          resolution: InvalidNamedReadResolution
            recoveryElement: <null>
          correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
          staticType: InvalidType
        IntegerLiteral
          literal: 0
          correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::b
          staticType: int
      arguments(v1)
        SimpleIdentifier
          token: undefined
          correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
          element: <null>
          staticType: InvalidType
        IntegerLiteral
          literal: 0
          correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::b
          staticType: int
      rightParenthesis: )
    staticType: A
  name: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      SimpleIdentifier
        token: undefined
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
        element: <null>
        staticType: InvalidType
      IntegerLiteral
        literal: 0
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::b
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@class::A::@constructor::new
''');

    // The value and the evaluation error are both available to clients,
    // although the constant verifier doesn't report the error.
    _assertAnnotationValueText(node, r'''
A
  a: int null
  b: int 0
  constructorInvocation
    constructor: <testLibrary>::@class::A::@constructor::new
    positionalArguments
      0: int null
      1: int 0
''');
    expect(
      node.elementAnnotation!.constantEvaluationErrors!.map(
        (e) => e.diagnosticCode,
      ),
      [diag.constWithNonConstantArgument],
    );
  }

  test_value_class_unnamedConstructor_undefinedNameArgument_deadBranch() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  final int a;
  const A(this.a);
}

@A(true ? 0 : undefined)
//            ^^^^^^^^^
// [diag.undefinedUnqualifiedNameReadNotFoundConstant] Undefined name 'undefined'.
// [diag.deadCode] Dead code.
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A
      element: <testLibrary>::@class::A::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        ConditionalExpression
          condition2: BooleanLiteral
            literal: true
            staticType: bool
          question: ?
          thenExpression2: IntegerLiteral
            literal: 0
            staticType: int
          colon: :
          elseExpression2: UnqualifiedNameExpression
            name: undefined
            resolution: InvalidNamedReadResolution
              recoveryElement: <null>
            staticType: InvalidType
          elseExpression(v1): SimpleIdentifier
            token: undefined
            element: <null>
            staticType: InvalidType
          correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
          staticType: InvalidType
      rightParenthesis: )
    staticType: A
  name: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      ConditionalExpression
        condition: BooleanLiteral
          literal: true
          staticType: bool
        question: ?
        thenExpression: IntegerLiteral
          literal: 0
          staticType: int
        colon: :
        elseExpression: SimpleIdentifier
          token: undefined
          element: <null>
          staticType: InvalidType
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
        staticType: InvalidType
    rightParenthesis: )
  element: <testLibrary>::@class::A::@constructor::new
''');

    // The evaluation error is available to clients, although the constant
    // verifier doesn't report it.
    _assertAnnotationValueText(node, r'''
A
  a: int null
  constructorInvocation
    constructor: <testLibrary>::@class::A::@constructor::new
    positionalArguments
      0: int null
''');
    expect(
      node.elementAnnotation!.constantEvaluationErrors!.map(
        (e) => e.diagnosticCode,
      ),
      [diag.invalidConstant],
    );
  }

  test_value_class_unnamedConstructor_withNestedConstructorInvocation() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class C {
  const C();
}

class D {
  final C c;
  const D(this.c);
}

@D(const C())
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: D
        element: <testLibrary>::@class::D
        type: D
      element: <testLibrary>::@class::D::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        TypeQualifiedConstructorInvocation
          keyword: const
          constructorReference: ConstructorReference2
            qualifier: ConstructorQualifier
              name: C
              element: <testLibrary>::@class::C
              type: C
            element: <testLibrary>::@class::C::@constructor::new
          argumentList: ArgumentList
            leftParenthesis: (
            rightParenthesis: )
          correspondingParameter: <testLibrary>::@class::D::@constructor::new::@formalParameter::c
          staticType: C
      arguments(v1)
        InstanceCreationExpression
          keyword: const
          constructorName: ConstructorName
            type: NamedType
              name: C
              element: <testLibrary>::@class::C
              type: C
            element: <testLibrary>::@class::C::@constructor::new
          argumentList: ArgumentList
            leftParenthesis: (
            rightParenthesis: )
          correspondingParameter: <testLibrary>::@class::D::@constructor::new::@formalParameter::c
          staticType: C
      rightParenthesis: )
    staticType: D
  name: SimpleIdentifier
    token: D
    element: <testLibrary>::@class::D
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      InstanceCreationExpression
        keyword: const
        constructorName: ConstructorName
          type: NamedType
            name: C
            element: <testLibrary>::@class::C
            type: C
          element: <testLibrary>::@class::C::@constructor::new
        argumentList: ArgumentList
          leftParenthesis: (
          rightParenthesis: )
        correspondingParameter: <testLibrary>::@class::D::@constructor::new::@formalParameter::c
        staticType: C
    rightParenthesis: )
  element: <testLibrary>::@class::D::@constructor::new
''');

    _assertAnnotationValueText(node, r'''
D
  c: C
    constructorInvocation
      constructor: <testLibrary>::@class::C::@constructor::new
  constructorInvocation
    constructor: <testLibrary>::@class::D::@constructor::new
    positionalArguments
      0: C
        constructorInvocation
          constructor: <testLibrary>::@class::C::@constructor::new
''');
  }

  test_value_extensionType_namedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type const A.named(int it) {}

@A.named(42)
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@extensionType::A
        type: A
      selector: ConstructorSelector
        period: .
        name2: named
      element: <testLibrary>::@extensionType::A::@constructor::named
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: <testLibrary>::@extensionType::A::@constructor::named::@formalParameter::it
          staticType: int
      rightParenthesis: )
    staticType: A
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@extensionType::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: named
      element: <testLibrary>::@extensionType::A::@constructor::named
      staticType: null
    element: <testLibrary>::@extensionType::A::@constructor::named
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: <testLibrary>::@extensionType::A::@constructor::named::@formalParameter::it
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@extensionType::A::@constructor::named
''');

    _assertAnnotationValueText(node, r'''
int 42
  typeNotExtensionTypeErased: A
''');
  }

  test_value_extensionType_unnamedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type const A(int it) {}

@A(42)
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@extensionType::A
        type: A
      element: <testLibrary>::@extensionType::A::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: <testLibrary>::@extensionType::A::@constructor::new::@formalParameter::it
          staticType: int
      rightParenthesis: )
    staticType: A
  name: SimpleIdentifier
    token: A
    element: <testLibrary>::@extensionType::A
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: <testLibrary>::@extensionType::A::@constructor::new::@formalParameter::it
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@extensionType::A::@constructor::new
''');

    _assertAnnotationValueText(node, r'''
int 42
  typeNotExtensionTypeErased: A
''');
  }

  test_value_genericClass_downwards_inference_namedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  final List<List<T>> f;
  const A.named(this.f);
}

@A.named([])
void f() {}
''');

    var node = result.findNode.annotation('@A');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A<Object?>
      selector: ConstructorSelector
        period: .
        name2: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: Object?}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        ListLiteral
          leftBracket: [
          rightBracket: ]
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
            substitution: {T: Object?}
          staticType: List<List<Object?>>
      rightParenthesis: )
    staticType: A<Object?>
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: Object?}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: Object?}
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      ListLiteral
        leftBracket: [
        rightBracket: ]
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
          substitution: {T: Object?}
        staticType: List<List<Object?>>
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::named
    substitution: {T: Object?}
''');
    _assertAnnotationValueText(node, '''
A<Object?>
  f: List<List<Object?>>
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: Object?}
    positionalArguments
      0: List<List<Object?>>
''');
  }

  test_value_genericClass_downwards_inference_unnamedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
 class A<T> {
  final List<List<T>> f;
  const A(this.f);
}

@A([])
void f() {}
''');

    var node = result.findNode.annotation('@A');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A<Object?>
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: Object?}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        ListLiteral
          leftBracket: [
          rightBracket: ]
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
            substitution: {T: Object?}
          staticType: List<List<Object?>>
      rightParenthesis: )
    staticType: A<Object?>
  name: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      ListLiteral
        leftBracket: [
        rightBracket: ]
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
          substitution: {T: Object?}
        staticType: List<List<Object?>>
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: Object?}
''');
    _assertAnnotationValueText(node, r'''
A<Object?>
  f: List<List<Object?>>
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: Object?}
    positionalArguments
      0: List<List<Object?>>
''');
  }

  test_value_genericClass_inference_namedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  final T f;
  const A.named(this.f);
}

@A.named(42)
void f() {}
''');

    var node = result.findNode.annotation('@A');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A<int>
      selector: ConstructorSelector
        period: .
        name2: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: A<int>
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int}
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::named
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, '''
A<int>
  f: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_genericClass_inference_unnamedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
 class A<T> {
  final T f;
  const A(this.f);
}

@A(42)
void f() {}
''');

    var node = result.findNode.annotation('@A');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A<int>
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: A<int>
  name: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
A<int>
  f: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_genericClass_instanceGetter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  T get foo {}
//      ^^^
// [diag.bodyMightCompleteNormally] The body might complete normally, causing 'null' to be returned, but the return type, 'T', is a potentially non-nullable type.
}

@A.foo
// ^^^
// [diag.staticAccessToInstanceMember] Instance member 'foo' can't be accessed using static access.
void f() {}
''');

    var node = result.findNode.annotation('@A');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: ReceiverPropertyExtraction
    receiver: StaticQualifier
      name: A
      element: <testLibrary>::@class::A
    operator: .
    name: foo
    resolution: InvalidNamedReadResolution
      recoveryElement: <testLibrary>::@class::A::@getter::foo
    staticType: InvalidType
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@getter::foo
      staticType: null
    element: <testLibrary>::@class::A::@getter::foo
    staticType: null
  element: <testLibrary>::@class::A::@getter::foo
''');
  }

  test_value_genericClass_namedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  final int f;
  const A.named(this.f);
}

@A.named(42)
void f() {}
''');

    var node = result.findNode.annotation('@A');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A<dynamic>
      selector: ConstructorSelector
        period: .
        name2: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: dynamic}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
            substitution: {T: dynamic}
          staticType: int
      rightParenthesis: )
    staticType: A<dynamic>
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: dynamic}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: dynamic}
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
          substitution: {T: dynamic}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::named
    substitution: {T: dynamic}
''');
    _assertAnnotationValueText(node, '''
A<dynamic>
  f: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: dynamic}
    positionalArguments
      0: int 42
''');
  }

  test_value_genericClass_staticGetter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  static T get foo {}
//       ^
// [diag.typeParameterReferencedByStatic] Static members can't reference type parameters of the class.
}

@A.foo
// [diag.invalidAnnotation][column 1][length 6] Annotation must be either a const variable reference or const constructor invocation.
void f() {}
''');

    var node = result.findNode.annotation('@A');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: ReceiverPropertyExtraction
    receiver: StaticQualifier
      name: A
      element: <testLibrary>::@class::A
    operator: .
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::A::@getter::foo
      type: InvalidType
    staticType: InvalidType
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@getter::foo
      staticType: null
    element: <testLibrary>::@class::A::@getter::foo
    staticType: null
  element: <testLibrary>::@class::A::@getter::foo
''');
    _assertAnnotationValueText(node, '''
<null>
''');
  }

  test_value_genericClass_typeArguments_namedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  final T f;
  const A.named(this.f);
}

@A<int>.named(42)
void f() {}
''');

    var node = result.findNode.annotation('@A');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: <testLibrary>::@class::A
        type: A<int>
      selector: ConstructorSelector
        period: .
        name2: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: A<int>
  name: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  period: .
  constructorName: SimpleIdentifier
    token: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int}
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::named
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, '''
A<int>
  f: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_genericClass_typeArguments_unnamedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
 class A<T> {
  final T f;
  const A(this.f);
}

@A<int>(42)
void f() {}
''');

    var node = result.findNode.annotation('@A');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: <testLibrary>::@class::A
        type: A<int>
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: A<int>
  name: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
A<int>
  f: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_genericClass_unnamedConstructor_noGenericMetadata() async {
    writeTestPackageConfig(PackageConfigFileBuilder(), languageVersion: '2.12');
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  final T f;
  const A(this.f);
}

@A(42)
void f() {}
''');

    var node = result.findNode.annotation('@A');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A<dynamic>
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: dynamic}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
            substitution: {T: dynamic}
          staticType: int
      rightParenthesis: )
    staticType: A<dynamic>
  name: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
          substitution: {T: dynamic}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: dynamic}
''');
    _assertAnnotationValueText(node, r'''
A<dynamic>
  f: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: dynamic}
    positionalArguments
      0: int 42
''');
  }

  test_value_genericMixinApplication_inference_unnamedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
 class A<T> {
  final T f;
  const A(this.f);
}

mixin M {}

class B<T> = A<T> with M;

@B(42)
void f() {}
''');

    var node = result.findNode.annotation('@B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: B
        element: <testLibrary>::@class::B
        type: B<int>
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::B::@constructor::new
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFormalParameterElementImpl
            baseElement: <testLibrary>::@class::B::@constructor::new::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: B<int>
  name: SimpleIdentifier
    token: B
    element: <testLibrary>::@class::B
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::B::@constructor::new::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::B::@constructor::new
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
B<int>
  (super): A<int>
    f: int 42
    constructorInvocation
      constructor: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
      positionalArguments
        0: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::B::@constructor::new
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_genericMixinApplication_inference_unnamedConstructor_classTypeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
 class A<T> {
  final T f;
  const A(this.f);
}

mixin M {}

class B<T> = A<T> with M;

@B(42)
class C<T> = D with E;

class D {}
mixin E {}
''');

    var node = result.findNode.annotation('@B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: B
        element: <testLibrary>::@class::B
        type: B<int>
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::B::@constructor::new
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFormalParameterElementImpl
            baseElement: <testLibrary>::@class::B::@constructor::new::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: B<int>
  name: SimpleIdentifier
    token: B
    element: <testLibrary>::@class::B
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::B::@constructor::new::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::B::@constructor::new
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
B<int>
  (super): A<int>
    f: int 42
    constructorInvocation
      constructor: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
      positionalArguments
        0: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::B::@constructor::new
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_genericMixinApplication_inference_unnamedConstructor_functionTypeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
 class A<T> {
  final T f;
  const A(this.f);
}

mixin M {}

class B<T> = A<T> with M;

@B(42)
typedef T F<T>();
''');

    var node = result.findNode.annotation('@B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: B
        element: <testLibrary>::@class::B
        type: B<int>
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::B::@constructor::new
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFormalParameterElementImpl
            baseElement: <testLibrary>::@class::B::@constructor::new::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: B<int>
  name: SimpleIdentifier
    token: B
    element: <testLibrary>::@class::B
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::B::@constructor::new::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::B::@constructor::new
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
B<int>
  (super): A<int>
    f: int 42
    constructorInvocation
      constructor: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
      positionalArguments
        0: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::B::@constructor::new
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_genericMixinApplication_inference_unnamedConstructor_functionTypedFormalParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
 class A<T> {
  final T f;
  const A(this.f);
}

mixin M {}

class B<T> = A<T> with M;

f(@B(42) g()) {}
''');

    var node = result.findNode.annotation('@B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: B
        element: <testLibrary>::@class::B
        type: B<int>
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::B::@constructor::new
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFormalParameterElementImpl
            baseElement: <testLibrary>::@class::B::@constructor::new::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: B<int>
  name: SimpleIdentifier
    token: B
    element: <testLibrary>::@class::B
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::B::@constructor::new::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::B::@constructor::new
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
B<int>
  (super): A<int>
    f: int 42
    constructorInvocation
      constructor: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
      positionalArguments
        0: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::B::@constructor::new
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_genericMixinApplication_inference_unnamedConstructor_genericTypeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
 class A<T> {
  final T f;
  const A(this.f);
}

mixin M {}

class B<T> = A<T> with M;

@B(42)
typedef F = void Function();
''');

    var node = result.findNode.annotation('@B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: B
        element: <testLibrary>::@class::B
        type: B<int>
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::B::@constructor::new
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFormalParameterElementImpl
            baseElement: <testLibrary>::@class::B::@constructor::new::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: B<int>
  name: SimpleIdentifier
    token: B
    element: <testLibrary>::@class::B
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::B::@constructor::new::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::B::@constructor::new
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
B<int>
  (super): A<int>
    f: int 42
    constructorInvocation
      constructor: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
      positionalArguments
        0: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::B::@constructor::new
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_genericMixinApplication_inference_unnamedConstructor_methodDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
 class A<T> {
  final T f;
  const A(this.f);
}

mixin M {}

class B<T> = A<T> with M;

class C {
  @B(42)
  m() {}
}
''');

    var node = result.findNode.annotation('@B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: B
        element: <testLibrary>::@class::B
        type: B<int>
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::B::@constructor::new
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFormalParameterElementImpl
            baseElement: <testLibrary>::@class::B::@constructor::new::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: B<int>
  name: SimpleIdentifier
    token: B
    element: <testLibrary>::@class::B
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::B::@constructor::new::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::B::@constructor::new
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
B<int>
  (super): A<int>
    f: int 42
    constructorInvocation
      constructor: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
      positionalArguments
        0: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::B::@constructor::new
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_genericMixinApplication_typeArguments_unnamedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
 class A<T> {
  final T f;
  const A(this.f);
}

mixin M {}

class B<T> = A<T> with M;

@B<int>(42)
void f() {}
''');

    var node = result.findNode.annotation('@B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: B
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: <testLibrary>::@class::B
        type: B<int>
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::B::@constructor::new
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFormalParameterElementImpl
            baseElement: <testLibrary>::@class::B::@constructor::new::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: B<int>
  name: SimpleIdentifier
    token: B
    element: <testLibrary>::@class::B
    staticType: null
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFormalParameterElementImpl
          baseElement: <testLibrary>::@class::B::@constructor::new::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::B::@constructor::new
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
B<int>
  (super): A<int>
    f: int 42
    constructorInvocation
      constructor: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
      positionalArguments
        0: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::B::@constructor::new
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_invalid_class_staticMethod_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  static void foo<T>() {}
}

@A.foo<int>
//        ^
// [diag.annotationWithTypeArgumentsUninstantiated] An annotation with type arguments must be followed by an argument list.
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: FunctionInstantiation
    operand: ReceiverPropertyExtraction
      receiver: StaticQualifier
        name: A
        element: <testLibrary>::@class::A
      operator: .
      name: foo
      resolution: ExecutableTearOffResolution
        element: <testLibrary>::@class::A::@method::foo
        type: void Function<T>()
      staticType: void Function<T>()
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    staticType: void Function()
    typeArgumentTypes
      int
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@method::foo
      staticType: null
    element: <testLibrary>::@class::A::@method::foo
    staticType: null
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  element: <testLibrary>::@class::A::@method::foo
''');

    _assertAnnotationValueText(node, r'''
<null>
''');
  }

  test_value_invalid_constructorWithoutArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A();
}

@A
// [diag.noAnnotationConstructorArguments][column 1][length 2] Annotation creation must have arguments.
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeLiteral
    type: NamedType
      name: A
      element: <testLibrary>::@class::A
      type: A
    staticType: Type
  name: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A::@constructor::new
''');

    _assertAnnotationValueText(node, r'''
<null>
''');
    expect(node.elementAnnotation!.constantEvaluationErrors, isEmpty);
  }

  test_value_invalid_function() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void g() {}

@g
// [diag.invalidAnnotation][column 1][length 2] Annotation must be either a const variable reference or const constructor invocation.
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: UnqualifiedNameExpression
    name: g
    resolution: ExecutableTearOffResolution
      element: <testLibrary>::@function::g
      type: void Function()
    staticType: void Function()
  name: SimpleIdentifier
    token: g
    element: <testLibrary>::@function::g
    staticType: null
  element: <testLibrary>::@function::g
''');

    _assertAnnotationValueText(node, r'''
<null>
''');
    expect(node.elementAnnotation!.constantEvaluationErrors, isEmpty);
  }

  test_value_invalid_function_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo<T>() {}

@foo<int>
//      ^
// [diag.annotationWithTypeArgumentsUninstantiated] An annotation with type arguments must be followed by an argument list.
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: FunctionInstantiation
    operand: UnqualifiedNameExpression
      name: foo
      resolution: ExecutableTearOffResolution
        element: <testLibrary>::@function::foo
        type: void Function<T>()
      staticType: void Function<T>()
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    staticType: void Function()
    typeArgumentTypes
      int
  name: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: null
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  element: <testLibrary>::@function::foo
''');

    _assertAnnotationValueText(node, r'''
<null>
''');
  }

  test_value_invalid_nonConstConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A();
}

@A()
// [diag.constWithNonConst][column 2][length 3] The constructor being called isn't a const constructor.
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A
      element: <testLibrary>::@class::A::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    staticType: A
  name: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <testLibrary>::@class::A::@constructor::new
''');

    _assertAnnotationValueText(node, r'''
<null>
''');
    expect(node.elementAnnotation!.constantEvaluationErrors, isEmpty);
  }

  test_value_invalid_nonConstVariable() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
var x = 0;

@x
// [diag.invalidAnnotation][column 1][length 2] Annotation must be either a const variable reference or const constructor invocation.
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: UnqualifiedNameExpression
    name: x
    resolution: GetterInvocationResolution
      element: <testLibrary>::@getter::x
      type: int
    staticType: int
  name: SimpleIdentifier
    token: x
    element: <testLibrary>::@getter::x
    staticType: null
  element: <testLibrary>::@getter::x
''');

    _assertAnnotationValueText(node, r'''
<null>
''');
    expect(node.elementAnnotation!.constantEvaluationErrors, isEmpty);
  }

  test_value_invalid_prefix_function_typeArguments() async {
    newFile('$testPackageLibPath/a.dart', r'''
void foo<T>() {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

@prefix.foo<int>
//             ^
// [diag.annotationWithTypeArgumentsUninstantiated] An annotation with type arguments must be followed by an argument list.
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: FunctionInstantiation
    operand: ImportPrefixedNameExpression
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: foo
      resolution: ExecutableTearOffResolution
        element: package:test/a.dart::@function::foo
        type: void Function<T>()
      staticType: void Function<T>()
    typeArguments: TypeArgumentList
      leftBracket: <
      arguments
        NamedType
          name: int
          element: dart:core::@class::int
          type: int
      rightBracket: >
    staticType: void Function()
    typeArgumentTypes
      int
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: prefix
      element: <testLibraryFragment>::@prefix::prefix
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: package:test/a.dart::@function::foo
      staticType: null
    element: package:test/a.dart::@function::foo
    staticType: null
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  element: package:test/a.dart::@function::foo
''');

    _assertAnnotationValueText(node, r'''
<null>
''');
  }

  test_value_invalid_undefinedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A();
}

@A.named()
// ^^^^^
// [diag.constWithUndefinedConstructor] The class 'A' doesn't have a constant constructor 'named'.
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: A
        element: <testLibrary>::@class::A
        type: A
      selector: ConstructorSelector
        period: .
        name2: named
      element: <null>
    argumentList: ArgumentList
      leftParenthesis: (
      rightParenthesis: )
    staticType: A
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: named
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    rightParenthesis: )
  element: <null>
''');

    _assertAnnotationValueText(node, r'''
<null>
''');
    expect(node.elementAnnotation!.constantEvaluationErrors, isEmpty);
  }

  test_value_invalid_undefinedName() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
@undefined
// [diag.undefinedUnqualifiedNameReadNotFoundAnnotation][column 2][length 9] Undefined name 'undefined' used as an annotation.
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: UnqualifiedNameExpression
    name: undefined
    resolution: InvalidNamedReadResolution
      recoveryElement: <null>
    staticType: InvalidType
  name: SimpleIdentifier
    token: undefined
    element: <null>
    staticType: null
  element: <null>
''');

    _assertAnnotationValueText(node, r'''
<null>
''');
    expect(node.elementAnnotation!.constantEvaluationErrors, isEmpty);
  }

  test_value_otherLibrary_implicitConst() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  final int f;
  const A(this.f);
}

class B {
  final A a;
  const B(this.a);
}

@B( A(42) )
class C {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart';

void f(C c) {}
''');

    var classC = result.findNode.namedType('C c').element as ClassElement;
    var annotation = classC.metadata.annotations.first;
    _assertElementAnnotationValueText(annotation, r'''
B
  a: A
    f: int 42
    constructorInvocation
      constructor: package:test/a.dart::@class::A::@constructor::new
      positionalArguments
        0: int 42
  constructorInvocation
    constructor: package:test/a.dart::@class::B::@constructor::new
    positionalArguments
      0: A
        f: int 42
        constructorInvocation
          constructor: package:test/a.dart::@class::A::@constructor::new
          positionalArguments
            0: int 42
''');
  }

  test_value_otherLibrary_namedConstructor() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  final int f;
  const A.named(this.f);
}
''');

    newFile('$testPackageLibPath/b.dart', r'''
import 'a.dart';

@A.named(42)
class B {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'b.dart';

void f(B b) {}
''');

    var classB = result.findNode.namedType('B b').element! as ClassElement;
    var annotation = classB.metadata.annotations.first;
    _assertElementAnnotationValueText(annotation, r'''
A
  f: int 42
  constructorInvocation
    constructor: package:test/a.dart::@class::A::@constructor::named
    positionalArguments
      0: int 42
''');
  }

  test_value_otherLibrary_unnamedConstructor() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  final int f;
  const A(this.f);
}
''');

    newFile('$testPackageLibPath/b.dart', r'''
import 'a.dart';

@A(42)
class B {}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'b.dart';

void f(B b) {}
''');

    var classB = result.findNode.namedType('B b').element as ClassElement;
    var annotation = classB.metadata.annotations.first;
    _assertElementAnnotationValueText(annotation, r'''
A
  f: int 42
  constructorInvocation
    constructor: package:test/a.dart::@class::A::@constructor::new
    positionalArguments
      0: int 42
''');
  }

  test_value_prefix_class_namedConstructor() async {
    newFile('$testPackageLibPath/a.dart', r'''
 class A {
  final int f;
  const A.named(this.f);
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

@prefix.A.named(42)
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        importPrefix: ImportPrefixReference
          name: prefix
          period: .
          element: <testLibraryFragment>::@prefix::prefix
        name: A
        element: package:test/a.dart::@class::A
        type: A
      selector: ConstructorSelector
        period: .
        name2: named
      element: package:test/a.dart::@class::A::@constructor::named
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: package:test/a.dart::@class::A::@constructor::named::@formalParameter::f
          staticType: int
      rightParenthesis: )
    staticType: A
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: prefix
      element: <testLibraryFragment>::@prefix::prefix
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: A
      element: package:test/a.dart::@class::A
      staticType: null
    element: package:test/a.dart::@class::A
    staticType: null
  period: .
  constructorName: SimpleIdentifier
    token: named
    element: package:test/a.dart::@class::A::@constructor::named
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: package:test/a.dart::@class::A::@constructor::named::@formalParameter::f
        staticType: int
    rightParenthesis: )
  element: package:test/a.dart::@class::A::@constructor::named
''');

    _assertAnnotationValueText(node, '''
A
  f: int 42
  constructorInvocation
    constructor: package:test/a.dart::@class::A::@constructor::named
    positionalArguments
      0: int 42
''');
  }

  test_value_prefix_class_staticConstField() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  static const int foo = 42;
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

@prefix.A.foo
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: ReceiverPropertyExtraction
    receiver: StaticQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: A
      element: package:test/a.dart::@class::A
    operator: .
    name: foo
    resolution: GetterInvocationResolution
      element: package:test/a.dart::@class::A::@getter::foo
      type: int
    staticType: int
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: prefix
      element: <testLibraryFragment>::@prefix::prefix
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: A
      element: package:test/a.dart::@class::A
      staticType: null
    element: package:test/a.dart::@class::A
    staticType: null
  period: .
  constructorName: SimpleIdentifier
    token: foo
    element: package:test/a.dart::@class::A::@getter::foo
    staticType: null
  element: package:test/a.dart::@class::A::@getter::foo
''');

    _assertAnnotationValueText(node, '''
int 42
  variable: package:test/a.dart::@class::A::@field::foo
''');
  }

  test_value_prefix_class_unnamedConstructor() async {
    newFile('$testPackageLibPath/a.dart', r'''
 class A {
  final int f;
  const A(this.f);
}
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

@prefix.A(42)
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        importPrefix: ImportPrefixReference
          name: prefix
          period: .
          element: <testLibraryFragment>::@prefix::prefix
        name: A
        element: package:test/a.dart::@class::A
        type: A
      element: package:test/a.dart::@class::A::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: package:test/a.dart::@class::A::@constructor::new::@formalParameter::f
          staticType: int
      rightParenthesis: )
    staticType: A
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: prefix
      element: <testLibraryFragment>::@prefix::prefix
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: A
      element: package:test/a.dart::@class::A
      staticType: null
    element: package:test/a.dart::@class::A
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: package:test/a.dart::@class::A::@constructor::new::@formalParameter::f
        staticType: int
    rightParenthesis: )
  element: package:test/a.dart::@class::A::@constructor::new
''');

    _assertAnnotationValueText(node, '''
A
  f: int 42
  constructorInvocation
    constructor: package:test/a.dart::@class::A::@constructor::new
    positionalArguments
      0: int 42
''');
  }

  test_value_prefix_topLevelVariable() async {
    newFile('$testPackageLibPath/a.dart', r'''
const foo = 42;
''');

    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

@prefix.foo
void f() {}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: ImportPrefixedNameExpression
    importPrefix: ImportPrefixReference
      name: prefix
      period: .
      element: <testLibraryFragment>::@prefix::prefix
    name: foo
    resolution: GetterInvocationResolution
      element: package:test/a.dart::@getter::foo
      type: int
    staticType: int
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: prefix
      element: <testLibraryFragment>::@prefix::prefix
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: package:test/a.dart::@getter::foo
      staticType: null
    element: package:test/a.dart::@getter::foo
    staticType: null
  element: package:test/a.dart::@getter::foo
''');

    _assertAnnotationValueText(node, '''
int 42
  variable: package:test/a.dart::@topLevelVariable::foo
''');
  }

  test_value_prefix_typeAlias_class_staticConstField() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  static const int foo = 42;
}

typedef B = A;
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

@prefix.B.foo
void f() {}
''');

    var node = result.findNode.annotation('@prefix.B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: ReceiverPropertyExtraction
    receiver: StaticQualifier
      importPrefix: ImportPrefixReference
        name: prefix
        period: .
        element: <testLibraryFragment>::@prefix::prefix
      name: B
      element: package:test/a.dart::@typeAlias::B
    operator: .
    name: foo
    resolution: GetterInvocationResolution
      element: package:test/a.dart::@class::A::@getter::foo
      type: int
    staticType: int
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: prefix
      element: <testLibraryFragment>::@prefix::prefix
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: B
      element: package:test/a.dart::@typeAlias::B
      staticType: null
    element: package:test/a.dart::@typeAlias::B
    staticType: null
  period: .
  constructorName: SimpleIdentifier
    token: foo
    element: package:test/a.dart::@class::A::@getter::foo
    staticType: null
  element: package:test/a.dart::@class::A::@getter::foo
''');
    _assertAnnotationValueText(node, '''
int 42
  variable: package:test/a.dart::@class::A::@field::foo
''');
  }

  test_value_prefix_typeAlias_generic_class_generic_all_inference_namedConstructor() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T> {
  final T f;
  const A.named(this.f);
}

typedef B<U> = A<U>;
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

@prefix.B.named(42)
void f() {}
''');

    var node = result.findNode.annotation('@prefix.B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        importPrefix: ImportPrefixReference
          name: prefix
          period: .
          element: <testLibraryFragment>::@prefix::prefix
        name: B
        element: package:test/a.dart::@typeAlias::B
        type: A<int>
      selector: ConstructorSelector
        period: .
        name2: named
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@class::A::@constructor::named
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: package:test/a.dart::@class::A::@constructor::named::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: A<int>
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: prefix
      element: <testLibraryFragment>::@prefix::prefix
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: B
      element: package:test/a.dart::@typeAlias::B
      staticType: null
    element: package:test/a.dart::@typeAlias::B
    staticType: null
  period: .
  constructorName: SimpleIdentifier
    token: named
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::A::@constructor::named
      substitution: {T: int}
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: package:test/a.dart::@class::A::@constructor::named::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: package:test/a.dart::@class::A::@constructor::named
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
A<int>
  f: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::A::@constructor::named
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_prefix_typeAlias_generic_class_generic_all_inference_unnamedConstructor() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T> {
  final T f;
  const A(this.f);
}

typedef B<U> = A<U>;
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

@prefix.B(42)
void f() {}
''');

    var node = result.findNode.annotation('@prefix.B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        importPrefix: ImportPrefixReference
          name: prefix
          period: .
          element: <testLibraryFragment>::@prefix::prefix
        name: B
        element: package:test/a.dart::@typeAlias::B
        type: A<int>
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@class::A::@constructor::new
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: package:test/a.dart::@class::A::@constructor::new::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: A<int>
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: prefix
      element: <testLibraryFragment>::@prefix::prefix
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: B
      element: package:test/a.dart::@typeAlias::B
      staticType: null
    element: package:test/a.dart::@typeAlias::B
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: package:test/a.dart::@class::A::@constructor::new::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: package:test/a.dart::@class::A::@constructor::new
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
A<int>
  f: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::A::@constructor::new
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_prefix_typeAlias_generic_class_generic_all_typeArguments_namedConstructor() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T> {
  final T f;
  const A.named(this.f);
}

typedef B<U> = A<U>;
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

@prefix.B<int>.named(42)
void f() {}
''');

    var node = result.findNode.annotation('@prefix.B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        importPrefix: ImportPrefixReference
          name: prefix
          period: .
          element: <testLibraryFragment>::@prefix::prefix
        name: B
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: package:test/a.dart::@typeAlias::B
        type: A<int>
      selector: ConstructorSelector
        period: .
        name2: named
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@class::A::@constructor::named
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: package:test/a.dart::@class::A::@constructor::named::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: A<int>
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: prefix
      element: <testLibraryFragment>::@prefix::prefix
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: B
      element: package:test/a.dart::@typeAlias::B
      staticType: null
    element: package:test/a.dart::@typeAlias::B
    staticType: null
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  period: .
  constructorName: SimpleIdentifier
    token: named
    element: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::A::@constructor::named
      substitution: {T: int}
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: package:test/a.dart::@class::A::@constructor::named::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: package:test/a.dart::@class::A::@constructor::named
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
A<int>
  f: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::A::@constructor::named
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_prefix_typeAlias_generic_class_generic_all_typeArguments_unnamedConstructor() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T> {
  final T f;
  const A(this.f);
}

typedef B<U> = A<U>;
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as prefix;

@prefix.B<int>(42)
void f() {}
''');

    var node = result.findNode.annotation('@prefix.B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        importPrefix: ImportPrefixReference
          name: prefix
          period: .
          element: <testLibraryFragment>::@prefix::prefix
        name: B
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: package:test/a.dart::@typeAlias::B
        type: A<int>
      element: SubstitutedConstructorElementImpl
        baseElement: package:test/a.dart::@class::A::@constructor::new
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: package:test/a.dart::@class::A::@constructor::new::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: A<int>
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: prefix
      element: <testLibraryFragment>::@prefix::prefix
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: B
      element: package:test/a.dart::@typeAlias::B
      staticType: null
    element: package:test/a.dart::@typeAlias::B
    staticType: null
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: package:test/a.dart::@class::A::@constructor::new::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: package:test/a.dart::@class::A::@constructor::new
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
A<int>
  f: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: package:test/a.dart::@class::A::@constructor::new
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_topLevelVariableDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const foo = 42;

@foo
void f() {}
''');

    _assertAtFoo42(result);
  }

  test_value_typeAlias_class_staticConstField() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  static const int foo = 42;
}

typedef B = A;

@B.foo
void f() {}
''');

    var node = result.findNode.annotation('@B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: ReceiverPropertyExtraction
    receiver: StaticQualifier
      name: B
      element: <testLibrary>::@typeAlias::B
    operator: .
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@class::A::@getter::foo
      type: int
    staticType: int
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@typeAlias::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@getter::foo
      staticType: null
    element: <testLibrary>::@class::A::@getter::foo
    staticType: null
  element: <testLibrary>::@class::A::@getter::foo
''');
    _assertAnnotationValueText(node, '''
int 42
  variable: <testLibrary>::@class::A::@field::foo
''');
  }

  test_value_typeAlias_generic_class_generic_1of2_typeArguments_namedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  final T t;
  final U u;
  const A.named(this.t, this.u);
}

typedef B<T> = A<T, double>;

@B<int>.named(42, 1.2)
void f() {}
''');

    var node = result.findNode.annotation('@B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: B
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: <testLibrary>::@typeAlias::B
        type: A<int, double>
      selector: ConstructorSelector
        period: .
        name2: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: int, U: double}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::t
            substitution: {T: int, U: double}
          staticType: int
        DoubleLiteral
          literal: 1.2
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::u
            substitution: {T: int, U: double}
          staticType: double
      rightParenthesis: )
    staticType: A<int, double>
  name: SimpleIdentifier
    token: B
    element: <testLibrary>::@typeAlias::B
    staticType: null
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  period: .
  constructorName: SimpleIdentifier
    token: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int, U: double}
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::t
          substitution: {T: int, U: double}
        staticType: int
      DoubleLiteral
        literal: 1.2
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::u
          substitution: {T: int, U: double}
        staticType: double
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::named
    substitution: {T: int, U: double}
''');
    _assertAnnotationValueText(node, r'''
A<int, double>
  t: int 42
  u: double 1.2
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int, U: double}
    positionalArguments
      0: int 42
      1: double 1.2
''');
  }

  test_value_typeAlias_generic_class_generic_1of2_typeArguments_unnamedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {
  final T t;
  final U u;
  const A(this.t, this.u);
}

typedef B<T> = A<T, double>;

@B<int>(42, 1.2)
void f() {}
''');

    var node = result.findNode.annotation('@B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: B
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: <testLibrary>::@typeAlias::B
        type: A<int, double>
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int, U: double}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::t
            substitution: {T: int, U: double}
          staticType: int
        DoubleLiteral
          literal: 1.2
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::u
            substitution: {T: int, U: double}
          staticType: double
      rightParenthesis: )
    staticType: A<int, double>
  name: SimpleIdentifier
    token: B
    element: <testLibrary>::@typeAlias::B
    staticType: null
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::t
          substitution: {T: int, U: double}
        staticType: int
      DoubleLiteral
        literal: 1.2
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::u
          substitution: {T: int, U: double}
        staticType: double
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: int, U: double}
''');
    _assertAnnotationValueText(node, r'''
A<int, double>
  t: int 42
  u: double 1.2
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int, U: double}
    positionalArguments
      0: int 42
      1: double 1.2
''');
  }

  test_value_typeAlias_generic_class_generic_all_inference_namedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  final T f;
  const A.named(this.f);
}

typedef B<U> = A<U>;

@B.named(42)
void f() {}
''');

    var node = result.findNode.annotation('@B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: B
        element: <testLibrary>::@typeAlias::B
        type: A<int>
      selector: ConstructorSelector
        period: .
        name2: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: A<int>
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@typeAlias::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int}
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::named
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
A<int>
  f: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_typeAlias_generic_class_generic_all_inference_unnamedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  final T f;
  const A(this.f);
}

typedef B<U> = A<U>;

@B(42)
void f() {}
''');

    var node = result.findNode.annotation('@B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: B
        element: <testLibrary>::@typeAlias::B
        type: A<int>
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: A<int>
  name: SimpleIdentifier
    token: B
    element: <testLibrary>::@typeAlias::B
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
A<int>
  f: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_typeAlias_generic_class_generic_all_typeArguments_namedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  final T f;
  const A.named(this.f);
}

typedef B<U> = A<U>;

@B<int>.named(42)
void f() {}
''');

    var node = result.findNode.annotation('@B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: B
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: <testLibrary>::@typeAlias::B
        type: A<int>
      selector: ConstructorSelector
        period: .
        name2: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: A<int>
  name: SimpleIdentifier
    token: B
    element: <testLibrary>::@typeAlias::B
    staticType: null
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  period: .
  constructorName: SimpleIdentifier
    token: named
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int}
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::named
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
A<int>
  f: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_typeAlias_generic_class_generic_all_typeArguments_unnamedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  final T f;
  const A(this.f);
}

typedef B<U> = A<U>;

@B<int>(42)
void f() {}
''');

    var node = result.findNode.annotation('@B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: B
        typeArguments: TypeArgumentList
          leftBracket: <
          arguments
            NamedType
              name: int
              element: dart:core::@class::int
              type: int
          rightBracket: >
        element: <testLibrary>::@typeAlias::B
        type: A<int>
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: A<int>
  name: SimpleIdentifier
    token: B
    element: <testLibrary>::@typeAlias::B
    staticType: null
  typeArguments: TypeArgumentList
    leftBracket: <
    arguments
      NamedType
        name: int
        element: dart:core::@class::int
        type: int
    rightBracket: >
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
A<int>
  f: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_typeAlias_notGeneric_class_generic_namedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  final T f;
  const A.named(this.f);
}

typedef B = A<int>;

@B.named(42)
void f() {}
''');

    var node = result.findNode.annotation('@B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: B
        element: <testLibrary>::@typeAlias::B
        type: A<int>
      selector: ConstructorSelector
        period: .
        name2: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: A<int>
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@typeAlias::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: named
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::named
        substitution: {T: int}
      staticType: null
    element: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int}
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::named
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
A<int>
  f: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::named
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_typeAlias_notGeneric_class_generic_unnamedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  final T f;
  const A(this.f);
}

typedef B = A<int>;

@B(42)
void f() {}
''');

    var node = result.findNode.annotation('@B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: B
        element: <testLibrary>::@typeAlias::B
        type: A<int>
      element: SubstitutedConstructorElementImpl
        baseElement: <testLibrary>::@class::A::@constructor::new
        substitution: {T: int}
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: SubstitutedFieldFormalParameterElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
            substitution: {T: int}
          staticType: int
      rightParenthesis: )
    staticType: A<int>
  name: SimpleIdentifier
    token: B
    element: <testLibrary>::@typeAlias::B
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: SubstitutedFieldFormalParameterElementImpl
          baseElement: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
          substitution: {T: int}
        staticType: int
    rightParenthesis: )
  element: SubstitutedConstructorElementImpl
    baseElement: <testLibrary>::@class::A::@constructor::new
    substitution: {T: int}
''');
    _assertAnnotationValueText(node, r'''
A<int>
  f: int 42
  constructorInvocation
    constructor: SubstitutedConstructorElementImpl
      baseElement: <testLibrary>::@class::A::@constructor::new
      substitution: {T: int}
    positionalArguments
      0: int 42
''');
  }

  test_value_typeAlias_notGeneric_class_notGeneric_namedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  final int f;
  const A.named(this.f);
}

typedef B = A;

@B.named(42)
void f() {}
''');

    var node = result.findNode.annotation('@B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: B
        element: <testLibrary>::@typeAlias::B
        type: A
      selector: ConstructorSelector
        period: .
        name2: named
      element: <testLibrary>::@class::A::@constructor::named
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
          staticType: int
      rightParenthesis: )
    staticType: A
  name: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@typeAlias::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: named
      element: <testLibrary>::@class::A::@constructor::named
      staticType: null
    element: <testLibrary>::@class::A::@constructor::named
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: <testLibrary>::@class::A::@constructor::named::@formalParameter::f
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@class::A::@constructor::named
''');
    _assertAnnotationValueText(node, r'''
A
  f: int 42
  constructorInvocation
    constructor: <testLibrary>::@class::A::@constructor::named
    positionalArguments
      0: int 42
''');
  }

  test_value_typeAlias_notGeneric_class_notGeneric_unnamedConstructor() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  final int f;
  const A(this.f);
}

typedef B = A;

@B(42)
void f() {}
''');

    var node = result.findNode.annotation('@B');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: TypeQualifiedConstructorInvocation
    constructorReference: ConstructorReference2
      qualifier: ConstructorQualifier
        name: B
        element: <testLibrary>::@typeAlias::B
        type: A
      element: <testLibrary>::@class::A::@constructor::new
    argumentList: ArgumentList
      leftParenthesis: (
      arguments2
        IntegerLiteral
          literal: 42
          correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
          staticType: int
      rightParenthesis: )
    staticType: A
  name: SimpleIdentifier
    token: B
    element: <testLibrary>::@typeAlias::B
    staticType: null
  arguments: ArgumentList
    leftParenthesis: (
    arguments
      IntegerLiteral
        literal: 42
        correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::f
        staticType: int
    rightParenthesis: )
  element: <testLibrary>::@class::A::@constructor::new
''');
    _assertAnnotationValueText(node, r'''
A
  f: int 42
  constructorInvocation
    constructor: <testLibrary>::@class::A::@constructor::new
    positionalArguments
      0: int 42
''');
  }

  void _assertAnnotationValueText(Annotation annotation, String expected) {
    var elementAnnotation = annotation.elementAnnotation!;
    _assertElementAnnotationValueText(elementAnnotation, expected);
  }

  void _assertAtFoo42(TestResolvedUnitResult result) {
    var node = result.findNode.annotation('@foo');
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: UnqualifiedNameExpression
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@getter::foo
      type: int
    staticType: int
  name: SimpleIdentifier
    token: foo
    element: <testLibrary>::@getter::foo
    staticType: null
  element: <testLibrary>::@getter::foo
''');

    var element = node.elementAnnotation!;
    _assertElementAnnotationValueText(element, r'''
int 42
  variable: <testLibrary>::@topLevelVariable::foo
''');
  }

  void _assertElementAnnotationValueText(
    ElementAnnotation annotation,
    String expected,
  ) {
    var value = annotation.computeConstantValue();
    assertDartObjectText(value, expected);
  }
}

@reflectiveTest
class MetadataResolutionTest_AnonymousMethodsExperiment
    extends PubPackageResolutionTest {
  @override
  List<Feature> get experimentalFeatures => [Feature.anonymous_methods];

  test_location_anonymousMethod_formalParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
const foo = 42;

void f() {
  0.(@foo p) => p;
}
''');

    var node = result.findNode.singleAnnotation;
    assertResolvedNodeText(node, r'''
Annotation
  atSign: @
  expression: UnqualifiedNameExpression
    name: foo
    resolution: GetterInvocationResolution
      element: <testLibrary>::@getter::foo
      type: int
    staticType: int
  name: SimpleIdentifier
    token: foo
    element: <testLibrary>::@getter::foo
    staticType: null
  element: <testLibrary>::@getter::foo
''');
  }
}
