// Copyright (c) 2018, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'context_collection_resolution.dart';
import 'node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(CommentResolutionTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class CommentResolutionTest extends PubPackageResolutionTest {
  test_associatedSetterAndGetter_setterInScope_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E1 on int {
  int get foo => 0;
}

/// [foo]
extension E2 on int {
  set foo(int value) {}
}
''');

    var node = result.findNode.commentReference('foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extension::E2::@setter::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E2::@setter::foo
    staticType: null
  element: <testLibrary>::@extension::E2::@setter::foo
''');
  }

  test_associatedSetterAndGetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
int get foo => 0;

set foo(int value) {}

/// [foo]
void f() {}
''');

    var node = result.findNode.commentReference('foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@getter::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@getter::foo
    staticType: null
  element: <testLibrary>::@getter::foo
''');
  }

  test_beforeClass_primaryConstructor_declaringFormalParameter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [p]
class A(final int p);
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@class::A::@getter::p
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@class::A::@getter::p
    staticType: null
  element: <testLibrary>::@class::A::@getter::p
''');
  }

  test_beforeClass_primaryConstructor_formalParameter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [p]
class A(int p);
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <null>
  expression: SimpleIdentifier
    token: p
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_beforeClass_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [foo]
class A {
  foo() {}
}
''');

    var node = result.findNode.commentReference('foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: null
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_beforeConstructor_fieldParameter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  final int p;

  /// [p]
  A(this.p);
}
''');

    var node = result.findNode.commentReference('p]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@class::A::@constructor::new::@formalParameter::p
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@class::A::@constructor::new::@formalParameter::p
    staticType: null
  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::p
''');
  }

  test_beforeConstructor_normalParameter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  /// [p]
  A(int p);
}''');

    var node = result.findNode.commentReference('p]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@class::A::@constructor::new::@formalParameter::p
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@class::A::@constructor::new::@formalParameter::p
    staticType: null
  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::p
''');
  }

  test_beforeConstructor_superParameter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A(int p);
}

class B extends A {
  /// [p]
  B(super.p);
}
''');

    var node = result.findNode.commentReference('p]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@class::B::@constructor::new::@formalParameter::p
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@class::B::@constructor::new::@formalParameter::p
    staticType: null
  element: <testLibrary>::@class::B::@constructor::new::@formalParameter::p
''');
  }

  test_beforeEnum_primaryConstructor_declaringFormalParameter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [p]
enum E(final int p) {
  v(0);
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@enum::E::@getter::p
      lookupInterface: <testLibrary>::@enum::E
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@enum::E::@getter::p
    staticType: null
  element: <testLibrary>::@enum::E::@getter::p
''');
  }

  test_beforeEnum_primaryConstructor_formalParameter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [p]
enum E(int p) {
  v(0);
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <null>
  expression: SimpleIdentifier
    token: p
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_beforeEnum_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// This is the [Samurai] kind.
enum Samurai {
  /// Use [int].
  WITH_SWORD,
  /// Like [WITH_SWORD], but only without one.
  WITHOUT_SWORD
}''');

    var node1 = result.findNode.commentReference('Samurai]');
    assertResolvedNodeText(node1, r'''
CommentReference
  components
    CommentReferenceComponent
      name: Samurai
      element: <testLibrary>::@enum::Samurai
  expression: SimpleIdentifier
    token: Samurai
    element: <testLibrary>::@enum::Samurai
    staticType: null
  element: <testLibrary>::@enum::Samurai
''');

    var node2 = result.findNode.commentReference('int]');
    assertResolvedNodeText(node2, r'''
CommentReference
  components
    CommentReferenceComponent
      name: int
      element: dart:core::@class::int
  expression: SimpleIdentifier
    token: int
    element: dart:core::@class::int
    staticType: null
  element: dart:core::@class::int
''');

    var node3 = result.findNode.commentReference('WITH_SWORD]');
    assertResolvedNodeText(node3, r'''
CommentReference
  components
    CommentReferenceComponent
      name: WITH_SWORD
      element: <testLibrary>::@enum::Samurai::@getter::WITH_SWORD
      lookupInterface: <testLibrary>::@enum::Samurai
  expression: SimpleIdentifier
    token: WITH_SWORD
    element: <testLibrary>::@enum::Samurai::@getter::WITH_SWORD
    staticType: null
  element: <testLibrary>::@enum::Samurai::@getter::WITH_SWORD
''');
  }

  test_beforeExtensionType_primaryConstructor_declaringFormalParameter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [p]
extension type A(int p) {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@extensionType::A::@getter::p
      lookupInterface: <testLibrary>::@extensionType::A
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@extensionType::A::@getter::p
    staticType: null
  element: <testLibrary>::@extensionType::A::@getter::p
''');
  }

  test_beforeFunction_blockBody_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [p]
foo(int p) {}
''');

    var node = result.findNode.commentReference('p]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@function::foo::@formalParameter::p
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@function::foo::@formalParameter::p
    staticType: null
  element: <testLibrary>::@function::foo::@formalParameter::p
''');
  }

  test_beforeFunction_expressionBody_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [p]
foo(int p) => null;
''');

    var node = result.findNode.commentReference('p]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@function::foo::@formalParameter::p
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@function::foo::@formalParameter::p
    staticType: null
  element: <testLibrary>::@function::foo::@formalParameter::p
''');
  }

  test_beforeFunctionTypeAlias_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
/// [p]
typedef Foo(int p);
''');

    var node = result.findNode.commentReference('p]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: p@40
  expression: SimpleIdentifier
    token: p
    element: p@40
    staticType: null
  element: p@40
''');
  }

  test_beforeGenericTypeAlias_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// Can resolve [T], [S], and [p].
typedef Foo<T> = Function<S>(int p);
''');

    var node1 = result.findNode.commentReference('T]');
    assertResolvedNodeText(node1, r'''
CommentReference
  components
    CommentReferenceComponent
      name: T
      element: #E0 T
  expression: SimpleIdentifier
    token: T
    element: #E0 T
    staticType: null
  element: #E0 T
''');

    var node2 = result.findNode.commentReference('S]');
    assertResolvedNodeText(node2, r'''
CommentReference
  components
    CommentReferenceComponent
      name: S
      element: #E0 S
  expression: SimpleIdentifier
    token: S
    element: #E0 S
    staticType: null
  element: #E0 S
''');

    var node3 = result.findNode.commentReference('p]');
    assertResolvedNodeText(node3, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: p@68
  expression: SimpleIdentifier
    token: p
    element: p@68
    staticType: null
  element: p@68
''');
  }

  test_beforeGetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [int]
get g => null;
''');

    var node = result.findNode.commentReference('int]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: int
      element: dart:core::@class::int
  expression: SimpleIdentifier
    token: int
    element: dart:core::@class::int
    staticType: null
  element: dart:core::@class::int
''');
  }

  test_beforeMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
abstract class A {
  /// [p1]
  ma(int p1);

  /// [p2]
  mb(int p2);

  /// [p3] and [p4]
  mc(int p3, Function() p4);

  /// [p5] and [p6]
  md(int p5, {int p6});
}
''');

    var node1 = result.findNode.commentReference('p1]');
    assertResolvedNodeText(node1, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p1
      element: <testLibrary>::@class::A::@method::ma::@formalParameter::p1
  expression: SimpleIdentifier
    token: p1
    element: <testLibrary>::@class::A::@method::ma::@formalParameter::p1
    staticType: null
  element: <testLibrary>::@class::A::@method::ma::@formalParameter::p1
''');

    var node2 = result.findNode.commentReference('p2]');
    assertResolvedNodeText(node2, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p2
      element: <testLibrary>::@class::A::@method::mb::@formalParameter::p2
  expression: SimpleIdentifier
    token: p2
    element: <testLibrary>::@class::A::@method::mb::@formalParameter::p2
    staticType: null
  element: <testLibrary>::@class::A::@method::mb::@formalParameter::p2
''');

    var node3 = result.findNode.commentReference('p3]');
    assertResolvedNodeText(node3, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p3
      element: <testLibrary>::@class::A::@method::mc::@formalParameter::p3
  expression: SimpleIdentifier
    token: p3
    element: <testLibrary>::@class::A::@method::mc::@formalParameter::p3
    staticType: null
  element: <testLibrary>::@class::A::@method::mc::@formalParameter::p3
''');

    var node4 = result.findNode.commentReference('p4]');
    assertResolvedNodeText(node4, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p4
      element: <testLibrary>::@class::A::@method::mc::@formalParameter::p4
  expression: SimpleIdentifier
    token: p4
    element: <testLibrary>::@class::A::@method::mc::@formalParameter::p4
    staticType: null
  element: <testLibrary>::@class::A::@method::mc::@formalParameter::p4
''');

    var node5 = result.findNode.commentReference('p5]');
    assertResolvedNodeText(node5, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p5
      element: <testLibrary>::@class::A::@method::md::@formalParameter::p5
  expression: SimpleIdentifier
    token: p5
    element: <testLibrary>::@class::A::@method::md::@formalParameter::p5
    staticType: null
  element: <testLibrary>::@class::A::@method::md::@formalParameter::p5
''');

    var node6 = result.findNode.commentReference('p6]');
    assertResolvedNodeText(node6, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p6
      element: <testLibrary>::@class::A::@method::md::@formalParameter::p6
  expression: SimpleIdentifier
    token: p6
    element: <testLibrary>::@class::A::@method::md::@formalParameter::p6
    staticType: null
  element: <testLibrary>::@class::A::@method::md::@formalParameter::p6
''');
  }

  test_beforePrimaryConstructorBody_declaringFormalParameter_inEnum_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E(final int p) {
  v(0);

  /// [p]
  this;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@enum::E::@constructor::new::@formalParameter::p
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@enum::E::@constructor::new::@formalParameter::p
    staticType: null
  element: <testLibrary>::@enum::E::@constructor::new::@formalParameter::p
''');
  }

  test_beforePrimaryConstructorBody_declaringFormalParameter_inExtensionType_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(int p) {
  /// [p]
  this;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@extensionType::A::@constructor::new::@formalParameter::p
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@extensionType::A::@constructor::new::@formalParameter::p
    staticType: null
  element: <testLibrary>::@extensionType::A::@constructor::new::@formalParameter::p
''');
  }

  test_beforePrimaryConstructorBody_declaringFormalParameter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A(final int p) {
  /// [p]
  this;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@class::A::@constructor::new::@formalParameter::p
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@class::A::@constructor::new::@formalParameter::p
    staticType: null
  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::p
''');
  }

  test_beforePrimaryConstructorBody_fieldFormalParameter_inEnum_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E(this.p) {
  v(0);

  final int p;

  /// [p]
  this;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@enum::E::@constructor::new::@formalParameter::p
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@enum::E::@constructor::new::@formalParameter::p
    staticType: null
  element: <testLibrary>::@enum::E::@constructor::new::@formalParameter::p
''');
  }

  test_beforePrimaryConstructorBody_fieldFormalParameter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A(this.p) {
  final int p;

  /// [p]
  this;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@class::A::@constructor::new::@formalParameter::p
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@class::A::@constructor::new::@formalParameter::p
    staticType: null
  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::p
''');
  }

  test_beforePrimaryConstructorBody_formalParameter_inEnum_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E(int p) {
  v(0);

  /// [p]
  this;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@enum::E::@constructor::new::@formalParameter::p
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@enum::E::@constructor::new::@formalParameter::p
    staticType: null
  element: <testLibrary>::@enum::E::@constructor::new::@formalParameter::p
''');
  }

  test_beforePrimaryConstructorBody_formalParameter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A(int p) {
  /// [p]
  this;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@class::A::@constructor::new::@formalParameter::p
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@class::A::@constructor::new::@formalParameter::p
    staticType: null
  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::p
''');
  }

  test_beforePrimaryConstructorBody_superFormalParameter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A(int p);

class B(super.p) extends A {
  /// [p]
  this;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@class::B::@constructor::new::@formalParameter::p
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@class::B::@constructor::new::@formalParameter::p
    staticType: null
  element: <testLibrary>::@class::B::@constructor::new::@formalParameter::p
''');
  }

  test_class_constructor_named_qualified() async {
    // TODO(srawlins): improve coverage regarding constructors, operators, the
    // 'new' keyword, and members on an extension on a type variable
    // (`extension <T> on T`).
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A.named();
}

/// [A.named]
void f() {}
''');

    var node = result.findNode.commentReference('A.named]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: named
      element: <testLibrary>::@class::A::@constructor::named
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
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
  element: <testLibrary>::@class::A::@constructor::named
''');
  }

  test_class_constructor_named_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
class A {
  A.named();
}

/// [self.A.named]
void f() {}
''');

    // TODO(srawlins): Set the type of named, and test it, here and below.
    var node = result.findNode.commentReference('A.named]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: named
      element: <testLibrary>::@class::A::@constructor::named
      lookupInterface: <testLibrary>::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@class::A
        staticType: null
      element: <testLibrary>::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: named
      element: <testLibrary>::@class::A::@constructor::named
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@constructor::named
''');
  }

  test_class_constructor_named_qualified_importPrefix_otherLibrary() async {
    newFile('$testPackageLibPath/a.dart', 'class A { A.named(); }');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as p;

/// [p.A.named]
void f() {}
''');
    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: package:test/a.dart::@class::A
    CommentReferenceComponent
      period: .
      name: named
      element: package:test/a.dart::@class::A::@constructor::named
      lookupInterface: package:test/a.dart::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: package:test/a.dart::@class::A
        staticType: null
      element: package:test/a.dart::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: named
      element: package:test/a.dart::@class::A::@constructor::named
      staticType: null
    staticType: null
  element: package:test/a.dart::@class::A::@constructor::named
''');
  }

  test_class_constructor_named_qualified_importPrefix_preferredOverField() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as p;
class A {
  A.foo();
  int foo = 0;
}

/// [p.A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@constructor::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@class::A
        staticType: null
      element: <testLibrary>::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@constructor::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@constructor::foo
''');
  }

  test_class_constructor_named_qualified_importPrefix_preferredOverGetter() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as p;
class A {
  A.foo();
  int get foo => 0;
}

/// [p.A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@constructor::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@class::A
        staticType: null
      element: <testLibrary>::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@constructor::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@constructor::foo
''');
  }

  test_class_constructor_named_qualified_importPrefix_preferredOverInheritedGetter() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as p;
class A {
  int get foo => 0;
}
class B extends A {
  B.foo();
}

/// [p.B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::B::@constructor::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: B
        element: <testLibrary>::@class::B
        staticType: null
      element: <testLibrary>::@class::B
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::B::@constructor::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::B::@constructor::foo
''');
  }

  test_class_constructor_named_qualified_importPrefix_preferredOverInheritedMethod() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as p;
class A {
  void foo() {}
}
class B extends A {
  B.foo();
}

/// [p.B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::B::@constructor::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: B
        element: <testLibrary>::@class::B
        staticType: null
      element: <testLibrary>::@class::B
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::B::@constructor::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::B::@constructor::foo
''');
  }

  test_class_constructor_named_qualified_importPrefix_preferredOverInheritedSetter() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as p;
class A {
  set foo(int value) {}
}
class B extends A {
  B.foo();
}

/// [p.B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::B::@constructor::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: B
        element: <testLibrary>::@class::B
        staticType: null
      element: <testLibrary>::@class::B
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::B::@constructor::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::B::@constructor::foo
''');
  }

  test_class_constructor_named_qualified_importPrefix_preferredOverMethod() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as p;
class A {
  A.foo();
  void foo() {}
}

/// [p.A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@constructor::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@class::A
        staticType: null
      element: <testLibrary>::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@constructor::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@constructor::foo
''');
  }

  test_class_constructor_named_qualified_importPrefix_preferredOverSetter() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as p;
class A {
  A.foo();
  set foo(int value) {}
}

/// [p.A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@constructor::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@class::A
        staticType: null
      element: <testLibrary>::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@constructor::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@constructor::foo
''');
  }

  test_class_constructor_named_qualified_onTypedef_preferredOverMethod() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A.foo();
  void foo() {}
}
typedef B = A;

/// [B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@typeAlias::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@constructor::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@typeAlias::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@constructor::foo
      staticType: null
    element: <testLibrary>::@class::A::@constructor::foo
    staticType: null
  element: <testLibrary>::@class::A::@constructor::foo
''');
  }

  test_class_constructor_named_qualified_preferredOverField() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A.foo();
  int foo = 0;
}

/// [A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@constructor::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@constructor::foo
      staticType: null
    element: <testLibrary>::@class::A::@constructor::foo
    staticType: null
  element: <testLibrary>::@class::A::@constructor::foo
''');
  }

  test_class_constructor_named_qualified_preferredOverGetter() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A.foo();
  int get foo => 0;
}

/// [A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@constructor::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@constructor::foo
      staticType: null
    element: <testLibrary>::@class::A::@constructor::foo
    staticType: null
  element: <testLibrary>::@class::A::@constructor::foo
''');
  }

  test_class_constructor_named_qualified_preferredOverInheritedGetter() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  int get foo => 0;
}
class B extends A {
  B.foo();
}

/// [B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::B::@constructor::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@class::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::B::@constructor::foo
      staticType: null
    element: <testLibrary>::@class::B::@constructor::foo
    staticType: null
  element: <testLibrary>::@class::B::@constructor::foo
''');
  }

  test_class_constructor_named_qualified_preferredOverInheritedMethod() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  void foo() {}
}
class B extends A {
  B.foo();
}

/// [B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::B::@constructor::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@class::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::B::@constructor::foo
      staticType: null
    element: <testLibrary>::@class::B::@constructor::foo
    staticType: null
  element: <testLibrary>::@class::B::@constructor::foo
''');
  }

  test_class_constructor_named_qualified_preferredOverInheritedSetter() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  set foo(int value) {}
}
class B extends A {
  B.foo();
}

/// [B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::B::@constructor::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@class::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::B::@constructor::foo
      staticType: null
    element: <testLibrary>::@class::B::@constructor::foo
    staticType: null
  element: <testLibrary>::@class::B::@constructor::foo
''');
  }

  test_class_constructor_named_qualified_preferredOverMethod() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A.foo();
  void foo() {}
}

/// [A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@constructor::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@constructor::foo
      staticType: null
    element: <testLibrary>::@class::A::@constructor::foo
    staticType: null
  element: <testLibrary>::@class::A::@constructor::foo
''');
  }

  test_class_constructor_named_qualified_preferredOverSetter() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A.foo();
  set foo(int value) {}
}

/// [A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@constructor::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@constructor::foo
      staticType: null
    element: <testLibrary>::@class::A::@constructor::foo
    staticType: null
  element: <testLibrary>::@class::A::@constructor::foo
''');
  }

  test_class_constructor_named_unqualified_inMember() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A.named();

  /// [named]
  void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: named
      element: <null>
  expression: SimpleIdentifier
    token: named
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_class_constructor_unnamed_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A();
}

/// [A.new]
void f() {}
''');

    var node = result.findNode.commentReference('A.new]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: new
      element: <testLibrary>::@class::A::@constructor::new
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: new
      element: <testLibrary>::@class::A::@constructor::new
      staticType: null
    element: <testLibrary>::@class::A::@constructor::new
    staticType: null
  element: <testLibrary>::@class::A::@constructor::new
''');
  }

  test_class_constructor_unnamed_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
class A {
  A();
}

/// [self.A.new]
void f() {}
''');

    var node = result.findNode.commentReference('A.new]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: new
      element: <testLibrary>::@class::A::@constructor::new
      lookupInterface: <testLibrary>::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@class::A
        staticType: null
      element: <testLibrary>::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: new
      element: <testLibrary>::@class::A::@constructor::new
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@constructor::new
''');
  }

  test_class_extensionGetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
class A {}

extension E on A {
  int get foo => 0;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extension::E::@getter::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: null
  element: <testLibrary>::@extension::E::@getter::foo
''');
  }

  test_class_extensionMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
class A {}

extension E on A {
  void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extension::E::@method::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@method::foo
    staticType: null
  element: <testLibrary>::@extension::E::@method::foo
''');
  }

  test_class_extensionSetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
class A {}

extension E on A {
  set foo(int value) {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extension::E::@setter::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@setter::foo
    staticType: null
  element: <testLibrary>::@extension::E::@setter::foo
''');
  }

  test_class_instanceGetter_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  int get foo => 0;
}

/// [A.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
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

  test_class_instanceGetter_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
class A {
  int get foo => 0;
}

/// [self.A.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@class::A
        staticType: null
      element: <testLibrary>::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@getter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@getter::foo
''');
  }

  test_class_instanceGetter_qualified_importPrefix_inherited_preferredOverInheritedSetter() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as p;
class A {
  int get foo => 0;
  set foo(int value) {}
}
class B extends A {}

/// [p.B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: B
        element: <testLibrary>::@class::B
        staticType: null
      element: <testLibrary>::@class::B
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@getter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@getter::foo
''');
  }

  test_class_instanceGetter_qualified_importPrefix_onTypedef() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
class A {
  int get foo => 0;
}
typedef B = A;

/// [self.B.foo]
void f() {}
''');

    var node = result.findNode.commentReference('B.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: B
      element: <testLibrary>::@typeAlias::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: B
        element: <testLibrary>::@typeAlias::B
        staticType: null
      element: <testLibrary>::@typeAlias::B
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@getter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@getter::foo
''');
  }

  test_class_instanceGetter_qualified_inherited_preferredOverInheritedSetter() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  int get foo => 0;
  set foo(int value) {}
}
class B extends A {}

/// [B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@class::B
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

  test_class_instanceGetter_qualified_inheritedFromGeneric() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  T get foo => throw 0;
}

class B extends A<int> {}

/// [B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@class::B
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

  test_class_instanceGetter_qualified_onTypedef() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  int get foo => 0;
}
typedef B = A;

/// [B.foo]
void f() {}
''');

    var node = result.findNode.commentReference('B.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@typeAlias::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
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
  }

  test_class_instanceGetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
class A {
  int get foo => 0;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@getter::foo
    staticType: null
  element: <testLibrary>::@class::A::@getter::foo
''');
  }

  test_class_instanceGetter_unqualified_inherited() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  int get foo => 0;
}

class B extends A {
  /// [foo]
  void bar() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::B
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@getter::foo
    staticType: null
  element: <testLibrary>::@class::A::@getter::foo
''');
  }

  test_class_instanceGetter_unqualified_inheritedFromGeneric() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  T get foo => throw 0;
}

class B extends A<int> {
  /// [foo]
  void bar() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::B
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@getter::foo
    staticType: null
  element: <testLibrary>::@class::A::@getter::foo
''');
  }

  test_class_instanceMethod_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  void foo() {}
}

/// [A.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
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
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_class_instanceMethod_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
class A {
  void foo() {}
}

/// [self.A.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@class::A
        staticType: null
      element: <testLibrary>::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@method::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_class_instanceMethod_qualified_inherited() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  void foo() {}
}

class B extends A {}

/// [B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@class::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@method::foo
      staticType: null
    element: <testLibrary>::@class::A::@method::foo
    staticType: null
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_class_instanceMethod_qualified_inheritedFromInterface() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  void foo() {}
}

abstract class B implements A {}

/// [B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@class::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@method::foo
      staticType: null
    element: <testLibrary>::@class::A::@method::foo
    staticType: null
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_class_instanceMethod_qualified_inheritedFromMixin() async {
    var result = await resolveTestCodeWithDiagnostics('''
mixin M {
  void foo() {}
}

class B with M {}

/// [B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@mixin::M::@method::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@class::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@mixin::M::@method::foo
      staticType: null
    element: <testLibrary>::@mixin::M::@method::foo
    staticType: null
  element: <testLibrary>::@mixin::M::@method::foo
''');
  }

  test_class_instanceMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
class A {
  void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: null
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_class_instanceMethod_unqualified_sameNameAsConstructor() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A.foo();

  /// [foo]
  void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: null
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_class_instanceSetter_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  set foo(int _) {}
}

/// [A.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@setter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@setter::foo
      staticType: null
    element: <testLibrary>::@class::A::@setter::foo
    staticType: null
  element: <testLibrary>::@class::A::@setter::foo
''');
  }

  test_class_instanceSetter_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
class A {
  set foo(int value) {}
}

/// [self.A.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@setter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@class::A
        staticType: null
      element: <testLibrary>::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@setter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@setter::foo
''');
  }

  test_class_instanceSetter_qualified_importPrefix_inherited() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as p;
class A {
  set foo(int value) {}
}
class B extends A {}

/// [p.B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@setter::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: B
        element: <testLibrary>::@class::B
        staticType: null
      element: <testLibrary>::@class::B
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@setter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@setter::foo
''');
  }

  test_class_instanceSetter_qualified_importPrefix_inherited_onTypedef() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as p;
class A {
  set foo(int value) {}
}
class B extends A {}
typedef C = B;

/// [p.C.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: C
      element: <testLibrary>::@typeAlias::C
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@setter::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: C
        element: <testLibrary>::@typeAlias::C
        staticType: null
      element: <testLibrary>::@typeAlias::C
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@setter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@setter::foo
''');
  }

  test_class_instanceSetter_qualified_importPrefix_preferredOverInheritedGetter() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as p;
class A {
  int get foo => 0;
}
class B extends A {
  set foo(int value) {}
}

/// [p.B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::B::@setter::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: B
        element: <testLibrary>::@class::B
        staticType: null
      element: <testLibrary>::@class::B
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::B::@setter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::B::@setter::foo
''');
  }

  test_class_instanceSetter_qualified_inherited() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  set foo(int value) {}
}
class B extends A {}

/// [B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@setter::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@class::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@setter::foo
      staticType: null
    element: <testLibrary>::@class::A::@setter::foo
    staticType: null
  element: <testLibrary>::@class::A::@setter::foo
''');
  }

  test_class_instanceSetter_qualified_inherited_onTypedef() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  set foo(int value) {}
}
class B extends A {}
typedef C = B;

/// [C.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: C
      element: <testLibrary>::@typeAlias::C
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@setter::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: C
      element: <testLibrary>::@typeAlias::C
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@setter::foo
      staticType: null
    element: <testLibrary>::@class::A::@setter::foo
    staticType: null
  element: <testLibrary>::@class::A::@setter::foo
''');
  }

  test_class_instanceSetter_qualified_inheritedFromGeneric() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  set foo(T value) {}
}

class B extends A<int> {}

/// [B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@setter::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@class::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@setter::foo
      staticType: null
    element: <testLibrary>::@class::A::@setter::foo
    staticType: null
  element: <testLibrary>::@class::A::@setter::foo
''');
  }

  test_class_instanceSetter_qualified_preferredOverInheritedGetter() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  int get foo => 0;
}
class B extends A {
  set foo(int value) {}
}

/// [B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::B::@setter::foo
      lookupInterface: <testLibrary>::@class::B
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@class::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::B::@setter::foo
      staticType: null
    element: <testLibrary>::@class::B::@setter::foo
    staticType: null
  element: <testLibrary>::@class::B::@setter::foo
''');
  }

  test_class_instanceSetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
class A {
  set foo(int value) {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::A::@setter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@setter::foo
    staticType: null
  element: <testLibrary>::@class::A::@setter::foo
''');
  }

  test_class_instanceSetter_unqualified_inherited() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  set foo(int value) {}
}

/// [foo]
class B extends A {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::A::@setter::foo
      lookupInterface: <testLibrary>::@class::B
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@setter::foo
    staticType: null
  element: <testLibrary>::@class::A::@setter::foo
''');
  }

  test_class_instanceSetter_unqualified_preferredOverInheritedGetter() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  int get foo => 0;
}

/// [foo]
class B extends A {
  set foo(int value) {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::B::@setter::foo
      lookupInterface: <testLibrary>::@class::B
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::B::@setter::foo
    staticType: null
  element: <testLibrary>::@class::B::@setter::foo
''');
  }

  test_class_invalid_ambiguous_unqualified() async {
    newFile('$testPackageLibPath/a1.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/a2.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a1.dart';
//     ^^^^^^^^^
// [diag.unusedImport] Unused import: 'a1.dart'.
import 'a2.dart';
//     ^^^^^^^^^
// [diag.unusedImport] Unused import: 'a2.dart'.

/// [A]
//   ^
// [diag.ambiguousCommentReferenceName] The name 'A' is ambiguous because it is defined in the libraries 'package:test/a1.dart' and 'package:test/a2.dart'.
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: multiplyDefinedElement
        package:test/a1.dart::@class::A
        package:test/a2.dart::@class::A
  expression: SimpleIdentifier
    token: A
    element: multiplyDefinedElement
      package:test/a1.dart::@class::A
      package:test/a2.dart::@class::A
    staticType: null
  element: multiplyDefinedElement
    package:test/a1.dart::@class::A
    package:test/a2.dart::@class::A
''');
  }

  test_class_invalid_ambiguousExtension_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
class A {}

extension E1 on A {
  int get foo => 1;
}

extension E2 on A {
  int get foo => 2;
}
''');

    var node = result.findNode.commentReference('foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <null>
  expression: SimpleIdentifier
    token: foo
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_class_invalid_unresolved_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
class A {}
''');

    var node = result.findNode.commentReference('foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <null>
  expression: SimpleIdentifier
    token: foo
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_class_member_extensionMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  /// [foo]
  void bar() {}
}

extension E on A {
  void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extension::E::@method::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@method::foo
    staticType: null
  element: <testLibrary>::@extension::E::@method::foo
''');
  }

  test_class_member_extensionMethod_unqualified_generic() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A<T> {
  /// [foo]
  void bar() {}
}

extension E<T> on A<T> {
  void foo(T value) {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extension::E::@method::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@method::foo
    staticType: null
  element: <testLibrary>::@extension::E::@method::foo
''');
  }

  test_class_staticGetter_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  static int get foo => 0;
}

/// [A.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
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

  test_class_staticGetter_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
class A {
  static int get foo => 0;
}

/// [self.A.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@class::A
        staticType: null
      element: <testLibrary>::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@getter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@getter::foo
''');
  }

  test_class_staticGetter_qualified_importPrefix_onTypedef() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
class A {
  static int get foo => 0;
}
typedef B = A;

/// [self.B.foo]
void f() {}
''');

    var node = result.findNode.commentReference('B.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: B
      element: <testLibrary>::@typeAlias::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: B
        element: <testLibrary>::@typeAlias::B
        staticType: null
      element: <testLibrary>::@typeAlias::B
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@getter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@getter::foo
''');
  }

  test_class_staticGetter_qualified_onTypedef() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  static int get foo => 0;
}

typedef B = A;

/// [B.foo]
void f() {}
''');

    var node = result.findNode.commentReference('B.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@typeAlias::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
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
  }

  test_class_staticGetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
class A {
  static int get foo => 0;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@getter::foo
    staticType: null
  element: <testLibrary>::@class::A::@getter::foo
''');
  }

  test_class_staticGetter_unqualified_superclass() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  static int get foo => 0;
}

/// [foo]
class B extends A {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <null>
  expression: SimpleIdentifier
    token: foo
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_class_staticMethod_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  static void foo() {}
}

/// [A.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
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
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_class_staticMethod_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
class A {
  static void foo() {}
}

/// [self.A.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@class::A
        staticType: null
      element: <testLibrary>::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@method::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_class_staticMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
class A {
  static void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: null
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_class_staticMethod_unqualified_superclass() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  static void foo() {}
}

/// [foo]
class B extends A {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <null>
  expression: SimpleIdentifier
    token: foo
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_class_staticSetter_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  static set foo(int _) {}
}

/// [A.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@setter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@setter::foo
      staticType: null
    element: <testLibrary>::@class::A::@setter::foo
    staticType: null
  element: <testLibrary>::@class::A::@setter::foo
''');
  }

  test_class_staticSetter_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
class A {
  static set foo(int value) {}
}

/// [self.A.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@setter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@class::A
        staticType: null
      element: <testLibrary>::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@setter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@setter::foo
''');
  }

  test_class_staticSetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
class A {
  static set foo(int value) {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::A::@setter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@setter::foo
    staticType: null
  element: <testLibrary>::@class::A::@setter::foo
''');
  }

  test_class_staticSetter_unqualified_superclass() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  static set foo(int value) {}
}

/// [foo]
class B extends A {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <null>
  expression: SimpleIdentifier
    token: foo
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_docImport_associatedSetterAndGetter_setterInScope_unqualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
extension E1 on int {
  int get foo => 0;
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [foo]
extension E2 on int {
  set foo(int value) {}
}
''');

    var node = result.findNode.commentReference('foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extension::E2::@setter::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E2::@setter::foo
    staticType: null
  element: <testLibrary>::@extension::E2::@setter::foo
''');
  }

  test_docImport_associatedSetterAndGetter_unqualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
int get foo => 0;

set foo(int value) {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [foo]
void f() {}
''');

    var node = result.findNode.commentReference('foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: package:test/foo.dart::@getter::foo
  expression: SimpleIdentifier
    token: foo
    element: package:test/foo.dart::@getter::foo
    staticType: null
  element: package:test/foo.dart::@getter::foo
''');
  }

  test_docImport_class_constructor_named_qualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
class A {
  A.named();
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [A.named]
void f() {}
''');

    var node = result.findNode.commentReference('A.named]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/foo.dart::@class::A
    CommentReferenceComponent
      period: .
      name: named
      element: package:test/foo.dart::@class::A::@constructor::named
      lookupInterface: package:test/foo.dart::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: package:test/foo.dart::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: named
      element: package:test/foo.dart::@class::A::@constructor::named
      staticType: null
    element: package:test/foo.dart::@class::A::@constructor::named
    staticType: null
  element: package:test/foo.dart::@class::A::@constructor::named
''');
  }

  test_docImport_class_constructor_named_qualified_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {
  A.named();
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a.dart' as p;
library;

/// [p.A.named]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@docImportPrefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: package:test/a.dart::@class::A
    CommentReferenceComponent
      period: .
      name: named
      element: package:test/a.dart::@class::A::@constructor::named
      lookupInterface: package:test/a.dart::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@docImportPrefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: package:test/a.dart::@class::A
        staticType: null
      element: package:test/a.dart::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: named
      element: package:test/a.dart::@class::A::@constructor::named
      staticType: null
    staticType: null
  element: package:test/a.dart::@class::A::@constructor::named
''');
  }

  test_docImport_class_constructor_unnamed_qualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
class A {
  A();
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [A.new]
void f() {}
''');

    var node = result.findNode.commentReference('A.new]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/foo.dart::@class::A
    CommentReferenceComponent
      period: .
      name: new
      element: package:test/foo.dart::@class::A::@constructor::new
      lookupInterface: package:test/foo.dart::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: package:test/foo.dart::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: new
      element: package:test/foo.dart::@class::A::@constructor::new
      staticType: null
    element: package:test/foo.dart::@class::A::@constructor::new
    staticType: null
  element: package:test/foo.dart::@class::A::@constructor::new
''');
  }

  test_docImport_class_instanceGetter_qualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
class A {
  int get foo => 0;
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [A.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/foo.dart::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: package:test/foo.dart::@class::A::@getter::foo
      lookupInterface: package:test/foo.dart::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: package:test/foo.dart::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: package:test/foo.dart::@class::A::@getter::foo
      staticType: null
    element: package:test/foo.dart::@class::A::@getter::foo
    staticType: null
  element: package:test/foo.dart::@class::A::@getter::foo
''');
  }

  test_docImport_class_instanceMethod_invalid_ambiguous_qualified() async {
    newFile('$testPackageLibPath/a1.dart', r'''
class A {
  void foo() {}
}
''');
    newFile('$testPackageLibPath/a2.dart', r'''
class A {
  void foo() {}
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a1.dart';
/// @docImport 'a2.dart';
library;

/// [A.foo]
//   ^
// [diag.ambiguousCommentReferenceName] The name 'A' is ambiguous because it is defined in the libraries 'package:test/a1.dart' and 'package:test/a2.dart'.
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: multiplyDefinedElement
        package:test/a1.dart::@class::A
        package:test/a2.dart::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <null>
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: multiplyDefinedElement
        package:test/a1.dart::@class::A
        package:test/a2.dart::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_docImport_class_instanceMethod_qualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
class A {
  void foo() {}
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [A.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/foo.dart::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: package:test/foo.dart::@class::A::@method::foo
      lookupInterface: package:test/foo.dart::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: package:test/foo.dart::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: package:test/foo.dart::@class::A::@method::foo
      staticType: null
    element: package:test/foo.dart::@class::A::@method::foo
    staticType: null
  element: package:test/foo.dart::@class::A::@method::foo
''');
  }

  test_docImport_class_invalid_ambiguous_qualified_importPrefix() async {
    newFile('$testPackageLibPath/a1.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/a2.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a1.dart' as p;
/// @docImport 'a2.dart' as p;
library;

/// [p.A]
//     ^
// [diag.ambiguousCommentReferenceName] The name 'A' is ambiguous because it is defined in the libraries 'package:test/a1.dart' and 'package:test/a2.dart'.
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@docImportPrefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: multiplyDefinedElement
        package:test/a1.dart::@class::A
        package:test/a2.dart::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: p
      element: <testLibraryFragment>::@docImportPrefix::p
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: A
      element: multiplyDefinedElement
        package:test/a1.dart::@class::A
        package:test/a2.dart::@class::A
      staticType: null
    element: multiplyDefinedElement
      package:test/a1.dart::@class::A
      package:test/a2.dart::@class::A
    staticType: null
  element: multiplyDefinedElement
    package:test/a1.dart::@class::A
    package:test/a2.dart::@class::A
''');
  }

  test_docImport_class_invalid_ambiguous_unqualified() async {
    newFile('$testPackageLibPath/a1.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/a2.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a1.dart';
/// @docImport 'a2.dart';
library;

/// [A]
//   ^
// [diag.ambiguousCommentReferenceName] The name 'A' is ambiguous because it is defined in the libraries 'package:test/a1.dart' and 'package:test/a2.dart'.
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: multiplyDefinedElement
        package:test/a1.dart::@class::A
        package:test/a2.dart::@class::A
  expression: SimpleIdentifier
    token: A
    element: multiplyDefinedElement
      package:test/a1.dart::@class::A
      package:test/a2.dart::@class::A
    staticType: null
  element: multiplyDefinedElement
    package:test/a1.dart::@class::A
    package:test/a2.dart::@class::A
''');
  }

  test_docImport_class_invalid_unresolved_unqualified_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a.dart' as p;
library;

/// [A]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <null>
  expression: SimpleIdentifier
    token: A
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_docImport_class_qualified_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a.dart' as p;
library;

/// [p.A]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@docImportPrefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: package:test/a.dart::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: p
      element: <testLibraryFragment>::@docImportPrefix::p
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: A
      element: package:test/a.dart::@class::A
      staticType: null
    element: package:test/a.dart::@class::A
    staticType: null
  element: package:test/a.dart::@class::A
''');
  }

  test_docImport_class_qualified_importPrefix_inPart() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var part = getFile('$testPackageLibPath/part.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
/// @docImport 'a.dart' as p;
library;

part 'part.dart';
''',
      part: r'''
part of 'test.dart';

/// [p.A]
void f() {}
''',
    });

    var node = results[part]!.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@docImportPrefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: package:test/a.dart::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: p
      element: <testLibraryFragment>::@docImportPrefix::p
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: A
      element: package:test/a.dart::@class::A
      staticType: null
    element: package:test/a.dart::@class::A
    staticType: null
  element: package:test/a.dart::@class::A
''');
  }

  test_docImport_class_qualified_importPrefix_shadowedByImport() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
class B {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'b.dart' as p;
library;

import 'a.dart' as p;

/// [p.A] and [p.B].
p.A? f() => null;
''');

    var node = result.findNode.comment('/// [p.A]');
    assertResolvedNodeText(node, r'''
Comment
  references
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibraryFragment>::@prefix::p
        CommentReferenceComponent
          period: .
          name: A
          element: package:test/a.dart::@class::A
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibraryFragment>::@prefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: A
          element: package:test/a.dart::@class::A
          staticType: null
        element: package:test/a.dart::@class::A
        staticType: null
      element: package:test/a.dart::@class::A
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibraryFragment>::@prefix::p
        CommentReferenceComponent
          period: .
          name: B
          element: <null>
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibraryFragment>::@prefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: B
          element: <null>
          staticType: null
        element: <null>
        staticType: null
      element: <null>
  tokens
    /// [p.A] and [p.B].
''');
  }

  test_docImport_class_qualified_importPrefix_shared() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
class B {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a.dart' as p;
/// @docImport 'b.dart' as p;
library;

/// [p.A] and [p.B].
void f() {}
''');

    var node = result.findNode.comment('/// [p.A]');
    assertResolvedNodeText(node, r'''
Comment
  references
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibraryFragment>::@docImportPrefix::p
        CommentReferenceComponent
          period: .
          name: A
          element: package:test/a.dart::@class::A
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibraryFragment>::@docImportPrefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: A
          element: package:test/a.dart::@class::A
          staticType: null
        element: package:test/a.dart::@class::A
        staticType: null
      element: package:test/a.dart::@class::A
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibraryFragment>::@docImportPrefix::p
        CommentReferenceComponent
          period: .
          name: B
          element: package:test/b.dart::@class::B
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibraryFragment>::@docImportPrefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: B
          element: package:test/b.dart::@class::B
          staticType: null
        element: package:test/b.dart::@class::B
        staticType: null
      element: package:test/b.dart::@class::B
  tokens
    /// [p.A] and [p.B].
''');
  }

  test_docImport_class_staticGetter_qualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
class A {
  static int get foo => 0;
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [A.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/foo.dart::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: package:test/foo.dart::@class::A::@getter::foo
      lookupInterface: package:test/foo.dart::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: package:test/foo.dart::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: package:test/foo.dart::@class::A::@getter::foo
      staticType: null
    element: package:test/foo.dart::@class::A::@getter::foo
    staticType: null
  element: package:test/foo.dart::@class::A::@getter::foo
''');
  }

  test_docImport_class_staticMethod_qualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
class A {
  static void foo() {}
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [A.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/foo.dart::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: package:test/foo.dart::@class::A::@method::foo
      lookupInterface: package:test/foo.dart::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: package:test/foo.dart::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: package:test/foo.dart::@class::A::@method::foo
      staticType: null
    element: package:test/foo.dart::@class::A::@method::foo
    staticType: null
  element: package:test/foo.dart::@class::A::@method::foo
''');
  }

  test_docImport_class_staticSetter_qualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
class A {
  static set foo(int _) {}
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [A.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/foo.dart::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: package:test/foo.dart::@class::A::@setter::foo
      lookupInterface: package:test/foo.dart::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: package:test/foo.dart::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: package:test/foo.dart::@class::A::@setter::foo
      staticType: null
    element: package:test/foo.dart::@class::A::@setter::foo
    staticType: null
  element: package:test/foo.dart::@class::A::@setter::foo
''');
  }

  test_docImport_class_unqualified_hideCombinator() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
class B {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a.dart' hide A;
library;

/// [A] and [B].
void f() {}
''');

    var node = result.findNode.comment('/// [A]');
    assertResolvedNodeText(node, r'''
Comment
  references
    CommentReference
      components
        CommentReferenceComponent
          name: A
          element: <null>
      expression: SimpleIdentifier
        token: A
        element: <null>
        staticType: null
      element: <null>
    CommentReference
      components
        CommentReferenceComponent
          name: B
          element: package:test/a.dart::@class::B
      expression: SimpleIdentifier
        token: B
        element: package:test/a.dart::@class::B
        staticType: null
      element: package:test/a.dart::@class::B
  tokens
    /// [A] and [B].
''');
  }

  test_docImport_class_unqualified_hideCombinator_ambiguous() async {
    newFile('$testPackageLibPath/a1.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/a2.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a1.dart';
/// @docImport 'a2.dart' hide A;
library;

/// [A]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/a1.dart::@class::A
  expression: SimpleIdentifier
    token: A
    element: package:test/a1.dart::@class::A
    staticType: null
  element: package:test/a1.dart::@class::A
''');
  }

  test_docImport_class_unqualified_inSubpart() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var part = getFile('$testPackageLibPath/part.dart');
    var subpart = getFile('$testPackageLibPath/subpart.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
/// @docImport 'a.dart';
library;

part 'part.dart';
''',
      part: r'''
part of 'test.dart';

part 'subpart.dart';
''',
      subpart: r'''
part of 'part.dart';

/// [A]
void f() {}
''',
    });

    var node = results[subpart]!.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/a.dart::@class::A
  expression: SimpleIdentifier
    token: A
    element: package:test/a.dart::@class::A
    staticType: null
  element: package:test/a.dart::@class::A
''');
  }

  test_docImport_class_unqualified_shadowedByDeclaration() async {
    newFile('$testPackageLibPath/a1.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/a2.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a1.dart';
/// @docImport 'a2.dart';
library;

/// [A]
void f() {}

class A {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_docImport_class_unqualified_showCombinator() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
class B {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a.dart' show A;
library;

/// [A] and [B].
void f() {}
''');

    var node = result.findNode.comment('/// [A]');
    assertResolvedNodeText(node, r'''
Comment
  references
    CommentReference
      components
        CommentReferenceComponent
          name: A
          element: package:test/a.dart::@class::A
      expression: SimpleIdentifier
        token: A
        element: package:test/a.dart::@class::A
        staticType: null
      element: package:test/a.dart::@class::A
    CommentReference
      components
        CommentReferenceComponent
          name: B
          element: <null>
      expression: SimpleIdentifier
        token: B
        element: <null>
        staticType: null
      element: <null>
  tokens
    /// [A] and [B].
''');
  }

  test_docImport_directive_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a.dart' as p;
library;
''');

    var node = result.findNode.comment('@docImport');
    assertResolvedNodeText(node, r'''
Comment
  tokens
    /// @docImport 'a.dart' as p;
  docImports
    DocImport
      offset: 4
      import: ImportDirective
        importKeyword: import
        uri: SimpleStringLiteral
          literal: 'a.dart'
        asKeyword: as
        prefixName: p
        semicolon: ;
        prefix: SimpleIdentifier
          token: p
          element: <testLibraryFragment>::@docImportPrefix::p
          staticType: null
        libraryImport: LibraryImport
          uri: DirectiveUriWithLibrary
            uri: package:test/a.dart
''');
  }

  test_docImport_extension_instanceGetter_qualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
extension E on int {
  int get foo => 0;
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [E.foo]
void f() {}
''');

    var node = result.findNode.commentReference('E.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: E
      element: package:test/foo.dart::@extension::E
    CommentReferenceComponent
      period: .
      name: foo
      element: package:test/foo.dart::@extension::E::@getter::foo
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: package:test/foo.dart::@extension::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: package:test/foo.dart::@extension::E::@getter::foo
      staticType: null
    element: package:test/foo.dart::@extension::E::@getter::foo
    staticType: null
  element: package:test/foo.dart::@extension::E::@getter::foo
''');
  }

  test_docImport_extension_instanceMethod_qualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
extension E on int {
  void foo() {}
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [E.foo]
void f() {}
''');

    var node = result.findNode.commentReference('E.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: E
      element: package:test/foo.dart::@extension::E
    CommentReferenceComponent
      period: .
      name: foo
      element: package:test/foo.dart::@extension::E::@method::foo
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: package:test/foo.dart::@extension::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: package:test/foo.dart::@extension::E::@method::foo
      staticType: null
    element: package:test/foo.dart::@extension::E::@method::foo
    staticType: null
  element: package:test/foo.dart::@extension::E::@method::foo
''');
  }

  test_docImport_extension_instanceSetter_qualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
extension E on int {
  set foo(int _) {}
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [E.foo]
void f() {}
''');

    var node = result.findNode.commentReference('E.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: E
      element: package:test/foo.dart::@extension::E
    CommentReferenceComponent
      period: .
      name: foo
      element: package:test/foo.dart::@extension::E::@setter::foo
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: package:test/foo.dart::@extension::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: package:test/foo.dart::@extension::E::@setter::foo
      staticType: null
    element: package:test/foo.dart::@extension::E::@setter::foo
    staticType: null
  element: package:test/foo.dart::@extension::E::@setter::foo
''');
  }

  test_docImport_extension_staticGetter_qualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
extension E on int {
  static int get foo => 0;
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [E.foo]
void f() {}
''');

    var node = result.findNode.commentReference('E.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: E
      element: package:test/foo.dart::@extension::E
    CommentReferenceComponent
      period: .
      name: foo
      element: package:test/foo.dart::@extension::E::@getter::foo
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: package:test/foo.dart::@extension::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: package:test/foo.dart::@extension::E::@getter::foo
      staticType: null
    element: package:test/foo.dart::@extension::E::@getter::foo
    staticType: null
  element: package:test/foo.dart::@extension::E::@getter::foo
''');
  }

  test_docImport_extension_staticMethod_qualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
extension E on int {
  static void foo() {}
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [E.foo]
void f() {}
''');

    var node = result.findNode.commentReference('E.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: E
      element: package:test/foo.dart::@extension::E
    CommentReferenceComponent
      period: .
      name: foo
      element: package:test/foo.dart::@extension::E::@method::foo
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: package:test/foo.dart::@extension::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: package:test/foo.dart::@extension::E::@method::foo
      staticType: null
    element: package:test/foo.dart::@extension::E::@method::foo
    staticType: null
  element: package:test/foo.dart::@extension::E::@method::foo
''');
  }

  test_docImport_extension_staticSetter_qualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
extension E on int {
  static set foo(int _) {}
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [E.foo]
void f() {}
''');

    var node = result.findNode.commentReference('E.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: E
      element: package:test/foo.dart::@extension::E
    CommentReferenceComponent
      period: .
      name: foo
      element: package:test/foo.dart::@extension::E::@setter::foo
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: package:test/foo.dart::@extension::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: package:test/foo.dart::@extension::E::@setter::foo
      staticType: null
    element: package:test/foo.dart::@extension::E::@setter::foo
    staticType: null
  element: package:test/foo.dart::@extension::E::@setter::foo
''');
  }

  test_docImport_fromExport_unqualified() async {
    newFile('$testPackageLibPath/one.dart', r'''
class C {}
''');
    newFile('$testPackageLibPath/two.dart', r'''
export 'one.dart';
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'two.dart';
library;

/// [C]
void f() {}
''');

    var node = result.findNode.commentReference('C]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: C
      element: package:test/one.dart::@class::C
  expression: SimpleIdentifier
    token: C
    element: package:test/one.dart::@class::C
    staticType: null
  element: package:test/one.dart::@class::C
''');
  }

  test_docImport_fromExport_unqualified_sameElement() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
export 'a.dart';
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a.dart';
/// @docImport 'b.dart';
library;

/// [A]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/a.dart::@class::A
  expression: SimpleIdentifier
    token: A
    element: package:test/a.dart::@class::A
    staticType: null
  element: package:test/a.dart::@class::A
''');
  }

  test_docImport_importPrefix_unqualified() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a.dart' as p;
library;

/// [p]
void f() {}
''');

    nodeTextConfiguration.withImportPrefixScopeLibraries = true;

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@docImportPrefix::p
        scopeLibraries
          package:test/a.dart
  expression: SimpleIdentifier
    token: p
    element: <testLibraryFragment>::@docImportPrefix::p
      scopeLibraries
        package:test/a.dart
    staticType: null
  element: <testLibraryFragment>::@docImportPrefix::p
    scopeLibraries
      package:test/a.dart
''');
  }

  test_docImport_importPrefix_unqualified_shared() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
class B {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a.dart' as p;
/// @docImport 'b.dart' as p;
library;

/// [p]
//   ^
// [diag.ambiguousCommentReferencePrefix] The prefix 'p' can't be used to reference a library, because it's used to import more than one library: 'package:test/a.dart' and 'package:test/b.dart'.
void f() {}
''');

    nodeTextConfiguration.withImportPrefixScopeLibraries = true;

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@docImportPrefix::p
        scopeLibraries
          package:test/a.dart
          package:test/b.dart
  expression: SimpleIdentifier
    token: p
    element: <testLibraryFragment>::@docImportPrefix::p
      scopeLibraries
        package:test/a.dart
        package:test/b.dart
    staticType: null
  element: <testLibraryFragment>::@docImportPrefix::p
    scopeLibraries
      package:test/a.dart
      package:test/b.dart
''');
  }

  test_docImport_importPrefix_unqualified_shared_sameLibrary() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
class B {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a.dart' as p show A;
/// @docImport 'a.dart' as p show B;
library;

/// [p]
void f() {}
''');

    nodeTextConfiguration.withImportPrefixScopeLibraries = true;

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@docImportPrefix::p
        scopeLibraries
          package:test/a.dart
  expression: SimpleIdentifier
    token: p
    element: <testLibraryFragment>::@docImportPrefix::p
      scopeLibraries
        package:test/a.dart
    staticType: null
  element: <testLibraryFragment>::@docImportPrefix::p
    scopeLibraries
      package:test/a.dart
''');
  }

  test_docImport_importPrefix_unqualified_shared_uriDoesNotExist() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a.dart' as p;
/// @docImport 'b.dart' as p;
//             ^^^^^^^^
// [diag.uriDoesNotExistInDocImport] Target of URI doesn't exist: 'b.dart'.
library;

/// [p]
void f() {}
''');

    nodeTextConfiguration.withImportPrefixScopeLibraries = true;

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@docImportPrefix::p
        scopeLibraries
          package:test/a.dart
  expression: SimpleIdentifier
    token: p
    element: <testLibraryFragment>::@docImportPrefix::p
      scopeLibraries
        package:test/a.dart
    staticType: null
  element: <testLibraryFragment>::@docImportPrefix::p
    scopeLibraries
      package:test/a.dart
''');
  }

  test_docImport_importPrefix_wildcard() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a.dart' as _;
library;

/// [_] and [_.A].
void f() {}
''');

    var node = result.findNode.comment('/// [_]');
    assertResolvedNodeText(node, r'''
Comment
  references
    CommentReference
      components
        CommentReferenceComponent
          name: _
          element: <null>
      expression: SimpleIdentifier
        token: _
        element: <null>
        staticType: null
      element: <null>
    CommentReference
      components
        CommentReferenceComponent
          name: _
          element: <null>
        CommentReferenceComponent
          period: .
          name: A
          element: <null>
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: _
          element: <null>
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: A
          element: <null>
          staticType: null
        element: <null>
        staticType: null
      element: <null>
  tokens
    /// [_] and [_.A].
''');
  }

  test_docImport_newKeyword() async {
    newFile('$testPackageLibPath/foo.dart', r'''
class A {
  A();
  A.named();
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [new A] or [new A.named]
main() {}
''');

    var node = result.findNode.comment('[new A]');
    assertResolvedNodeText(node, r'''
Comment
  tokens
    /// [new A] or [new A.named]
''');
  }

  test_docImport_onEnumValue_unqualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
void foo() {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

enum E {
  /// [foo].
  one,
  two;
}
''');

    var node = result.findNode.commentReference('foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: package:test/foo.dart::@function::foo
  expression: SimpleIdentifier
    token: foo
    element: package:test/foo.dart::@function::foo
    staticType: null
  element: package:test/foo.dart::@function::foo
''');
  }

  test_docImport_onExtensionType_unqualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
void foo() {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [foo].
extension type ET(int it) {}
''');

    var node = result.findNode.commentReference('foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: package:test/foo.dart::@function::foo
  expression: SimpleIdentifier
    token: foo
    element: package:test/foo.dart::@function::foo
    staticType: null
  element: package:test/foo.dart::@function::foo
''');
  }

  test_docImport_onField_unqualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;
class C {
  /// Text [A].
  int x = 1;
}
''');

    var node = result.findNode.commentReference('A]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/foo.dart::@class::A
  expression: SimpleIdentifier
    token: A
    element: package:test/foo.dart::@class::A
    staticType: null
  element: package:test/foo.dart::@class::A
''');
  }

  test_docImport_onLibrary_multipleDirectives() async {
    newFile('$testPackageLibPath/a.dart', 'class A {}');
    newFile('$testPackageLibPath/b.dart', 'class B {}');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a.dart';
library;
/// @docImport 'b.dart';
library;
// [diag.multipleLibraryDirectives][column 1][length 7] Only one library directive may be declared in a file.

/// [A] and [B].
void f() {}
''');

    var node = result.findNode.comment('/// [A]');
    assertResolvedNodeText(node, r'''
Comment
  references
    CommentReference
      components
        CommentReferenceComponent
          name: A
          element: package:test/a.dart::@class::A
      expression: SimpleIdentifier
        token: A
        element: package:test/a.dart::@class::A
        staticType: null
      element: package:test/a.dart::@class::A
    CommentReference
      components
        CommentReferenceComponent
          name: B
          element: <null>
      expression: SimpleIdentifier
        token: B
        element: <null>
        staticType: null
      element: <null>
  tokens
    /// [A] and [B].
''');
  }

  test_docImport_onLibrary_unqualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
///
/// Text [A].
library;
''');

    var node = result.findNode.commentReference('A]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/foo.dart::@class::A
  expression: SimpleIdentifier
    token: A
    element: package:test/foo.dart::@class::A
    staticType: null
  element: package:test/foo.dart::@class::A
''');
  }

  test_docImport_onTopLevelFunction_unqualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
void foo() {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [foo].
void f() {}
''');

    var node = result.findNode.commentReference('foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: package:test/foo.dart::@function::foo
  expression: SimpleIdentifier
    token: foo
    element: package:test/foo.dart::@function::foo
    staticType: null
  element: package:test/foo.dart::@function::foo
''');
  }

  test_docImport_onTopLevelVariable_unqualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;
/// Text [A].
int x = 1;
''');

    var node = result.findNode.commentReference('A]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/foo.dart::@class::A
  expression: SimpleIdentifier
    token: A
    element: package:test/foo.dart::@class::A
    staticType: null
  element: package:test/foo.dart::@class::A
''');
  }

  test_docImport_onTypedef_unqualified() async {
    newFile('$testPackageLibPath/foo.dart', r'''
void foo() {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'foo.dart';
library;

/// [foo].
typedef T = int;
''');

    var node = result.findNode.commentReference('foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: package:test/foo.dart::@function::foo
  expression: SimpleIdentifier
    token: foo
    element: package:test/foo.dart::@function::foo
    staticType: null
  element: package:test/foo.dart::@function::foo
''');
  }

  test_docImport_partOf_class_invalid_unresolved_unqualified_inLibrary() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var part = getFile('$testPackageLibPath/part.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
part 'part.dart';

/// [A]
void f() {}
''',
      part: r'''
/// @docImport 'a.dart';
part of 'test.dart';
''',
    });

    var node = results[testFile]!.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <null>
  expression: SimpleIdentifier
    token: A
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_docImport_partOf_class_invalid_unresolved_unqualified_inSiblingPart() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var part1 = getFile('$testPackageLibPath/part1.dart');
    var part2 = getFile('$testPackageLibPath/part2.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
part 'part1.dart';
part 'part2.dart';
''',
      part1: r'''
/// @docImport 'a.dart';
part of 'test.dart';
''',
      part2: r'''
part of 'test.dart';

/// [A]
void f() {}
''',
    });

    var node = results[part2]!.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <null>
  expression: SimpleIdentifier
    token: A
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_docImport_partOf_class_qualified_importPrefix_extendsLibraryDocImportPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
class B {}
''');
    var part = getFile('$testPackageLibPath/part.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
/// @docImport 'a.dart' as p;
library;

part 'part.dart';

/// [p.B]
void f() {}
''',
      part: r'''
/// @docImport 'b.dart' as p;
part of 'test.dart';

/// [p.A] and [p.B].
void g() {}
''',
    });

    var node = results[part]!.findNode.comment('/// [p.A]');
    assertResolvedNodeText(node, r'''
Comment
  references
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibrary>::@fragment::package:test/part.dart::@docImportPrefix::p
        CommentReferenceComponent
          period: .
          name: A
          element: package:test/a.dart::@class::A
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibrary>::@fragment::package:test/part.dart::@docImportPrefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: A
          element: package:test/a.dart::@class::A
          staticType: null
        element: package:test/a.dart::@class::A
        staticType: null
      element: package:test/a.dart::@class::A
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibrary>::@fragment::package:test/part.dart::@docImportPrefix::p
        CommentReferenceComponent
          period: .
          name: B
          element: package:test/b.dart::@class::B
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibrary>::@fragment::package:test/part.dart::@docImportPrefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: B
          element: package:test/b.dart::@class::B
          staticType: null
        element: package:test/b.dart::@class::B
        staticType: null
      element: package:test/b.dart::@class::B
  tokens
    /// [p.A] and [p.B].
''');

    node = results[testFile]!.findNode.comment('/// [p.B]');
    assertResolvedNodeText(node, r'''
Comment
  references
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibraryFragment>::@docImportPrefix::p
        CommentReferenceComponent
          period: .
          name: B
          element: <null>
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibraryFragment>::@docImportPrefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: B
          element: <null>
          staticType: null
        element: <null>
        staticType: null
      element: <null>
  tokens
    /// [p.B]
''');
  }

  test_docImport_partOf_class_qualified_importPrefix_extendsLibraryDocImportPrefix_deferred() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
class B {}
''');
    var part = getFile('$testPackageLibPath/part.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
/// @docImport 'a.dart' deferred as p;
//                      ^^^^^^^^
// [diag.docImportCannotBeDeferred] Doc imports can't be deferred.
library;

part 'part.dart';
''',
      part: r'''
/// @docImport 'b.dart' as p;
part of 'test.dart';

/// [p.A] and [p.B].
void g() {}
''',
    });

    var node = results[part]!.findNode.comment('/// [p.A]');
    assertResolvedNodeText(node, r'''
Comment
  references
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibrary>::@fragment::package:test/part.dart::@docImportPrefix::p
        CommentReferenceComponent
          period: .
          name: A
          element: <null>
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibrary>::@fragment::package:test/part.dart::@docImportPrefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: A
          element: <null>
          staticType: null
        element: <null>
        staticType: null
      element: <null>
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibrary>::@fragment::package:test/part.dart::@docImportPrefix::p
        CommentReferenceComponent
          period: .
          name: B
          element: package:test/b.dart::@class::B
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibrary>::@fragment::package:test/part.dart::@docImportPrefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: B
          element: package:test/b.dart::@class::B
          staticType: null
        element: package:test/b.dart::@class::B
        staticType: null
      element: package:test/b.dart::@class::B
  tokens
    /// [p.A] and [p.B].
''');
  }

  test_docImport_partOf_class_qualified_importPrefix_extendsLibraryDocImportPrefix_shadowedByNoPrefix_getter() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/c.dart', r'''
class C {}
''');
    newFile('$testPackageLibPath/x.dart', r'''
int get p => 0;
''');
    var subpart = getFile('$testPackageLibPath/subpart.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
/// @docImport 'a.dart' as p;
library;

part 'part.dart';
''',
      getFile('$testPackageLibPath/part.dart'): r'''
/// @docImport 'x.dart';
part of 'test.dart';

part 'subpart.dart';
''',
      subpart: r'''
/// @docImport 'c.dart' as p;
part of 'part.dart';

/// [p.A] and [p.C].
void g() {}
''',
    });

    var node = results[subpart]!.findNode.comment('/// [p.A]');
    assertResolvedNodeText(node, r'''
Comment
  references
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibrary>::@fragment::package:test/subpart.dart::@docImportPrefix::p
        CommentReferenceComponent
          period: .
          name: A
          element: <null>
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibrary>::@fragment::package:test/subpart.dart::@docImportPrefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: A
          element: <null>
          staticType: null
        element: <null>
        staticType: null
      element: <null>
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibrary>::@fragment::package:test/subpart.dart::@docImportPrefix::p
        CommentReferenceComponent
          period: .
          name: C
          element: package:test/c.dart::@class::C
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibrary>::@fragment::package:test/subpart.dart::@docImportPrefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: C
          element: package:test/c.dart::@class::C
          staticType: null
        element: package:test/c.dart::@class::C
        staticType: null
      element: package:test/c.dart::@class::C
  tokens
    /// [p.A] and [p.C].
''');
  }

  test_docImport_partOf_class_qualified_importPrefix_extendsLibraryDocImportPrefix_shadowedByNoPrefix_setter() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/c.dart', r'''
class C {}
''');
    newFile('$testPackageLibPath/x.dart', r'''
set p(int _) {}
''');
    var subpart = getFile('$testPackageLibPath/subpart.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
/// @docImport 'a.dart' as p;
library;

part 'part.dart';
''',
      getFile('$testPackageLibPath/part.dart'): r'''
/// @docImport 'x.dart';
part of 'test.dart';

part 'subpart.dart';
''',
      subpart: r'''
/// @docImport 'c.dart' as p;
part of 'part.dart';

/// [p.A] and [p.C].
void g() {}
''',
    });

    var node = results[subpart]!.findNode.comment('/// [p.A]');
    assertResolvedNodeText(node, r'''
Comment
  references
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibrary>::@fragment::package:test/subpart.dart::@docImportPrefix::p
        CommentReferenceComponent
          period: .
          name: A
          element: <null>
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibrary>::@fragment::package:test/subpart.dart::@docImportPrefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: A
          element: <null>
          staticType: null
        element: <null>
        staticType: null
      element: <null>
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibrary>::@fragment::package:test/subpart.dart::@docImportPrefix::p
        CommentReferenceComponent
          period: .
          name: C
          element: package:test/c.dart::@class::C
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibrary>::@fragment::package:test/subpart.dart::@docImportPrefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: C
          element: package:test/c.dart::@class::C
          staticType: null
        element: package:test/c.dart::@class::C
        staticType: null
      element: package:test/c.dart::@class::C
  tokens
    /// [p.A] and [p.C].
''');
  }

  test_docImport_partOf_class_qualified_importPrefix_extendsPartDocImportPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
class B {}
''');
    newFile('$testPackageLibPath/c.dart', r'''
class C {}
''');
    var part = getFile('$testPackageLibPath/part.dart');
    var subpart = getFile('$testPackageLibPath/subpart.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
/// @docImport 'a.dart' as p;
library;

part 'part.dart';
''',
      part: r'''
/// @docImport 'b.dart' as p;
part of 'test.dart';

part 'subpart.dart';

/// [p.C]
void f() {}
''',
      subpart: r'''
/// @docImport 'c.dart' as p;
part of 'part.dart';

/// [p.A] and [p.B] and [p.C].
void g() {}
''',
    });

    var node = results[subpart]!.findNode.comment('/// [p.A]');
    assertResolvedNodeText(node, r'''
Comment
  references
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibrary>::@fragment::package:test/subpart.dart::@docImportPrefix::p
        CommentReferenceComponent
          period: .
          name: A
          element: package:test/a.dart::@class::A
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibrary>::@fragment::package:test/subpart.dart::@docImportPrefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: A
          element: package:test/a.dart::@class::A
          staticType: null
        element: package:test/a.dart::@class::A
        staticType: null
      element: package:test/a.dart::@class::A
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibrary>::@fragment::package:test/subpart.dart::@docImportPrefix::p
        CommentReferenceComponent
          period: .
          name: B
          element: package:test/b.dart::@class::B
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibrary>::@fragment::package:test/subpart.dart::@docImportPrefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: B
          element: package:test/b.dart::@class::B
          staticType: null
        element: package:test/b.dart::@class::B
        staticType: null
      element: package:test/b.dart::@class::B
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibrary>::@fragment::package:test/subpart.dart::@docImportPrefix::p
        CommentReferenceComponent
          period: .
          name: C
          element: package:test/c.dart::@class::C
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibrary>::@fragment::package:test/subpart.dart::@docImportPrefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: C
          element: package:test/c.dart::@class::C
          staticType: null
        element: package:test/c.dart::@class::C
        staticType: null
      element: package:test/c.dart::@class::C
  tokens
    /// [p.A] and [p.B] and [p.C].
''');

    node = results[part]!.findNode.comment('/// [p.C]');
    assertResolvedNodeText(node, r'''
Comment
  references
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibrary>::@fragment::package:test/part.dart::@docImportPrefix::p
        CommentReferenceComponent
          period: .
          name: C
          element: <null>
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibrary>::@fragment::package:test/part.dart::@docImportPrefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: C
          element: <null>
          staticType: null
        element: <null>
        staticType: null
      element: <null>
  tokens
    /// [p.C]
''');
  }

  test_docImport_partOf_class_qualified_importPrefix_extendsPartDocImportPrefix_shadowsNoPrefix() async {
    newFile('$testPackageLibPath/b.dart', r'''
class B {}
''');
    newFile('$testPackageLibPath/c.dart', r'''
class C {}
''');
    newFile('$testPackageLibPath/x.dart', r'''
int get p => 0;
''');
    var subpart = getFile('$testPackageLibPath/subpart.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
library;

part 'part.dart';
''',
      getFile('$testPackageLibPath/part.dart'): r'''
/// @docImport 'x.dart';
/// @docImport 'b.dart' as p;
part of 'test.dart';

part 'subpart.dart';
''',
      subpart: r'''
/// @docImport 'c.dart' as p;
part of 'part.dart';

/// [p.B] and [p.C].
void g() {}
''',
    });

    var node = results[subpart]!.findNode.comment('/// [p.B]');
    assertResolvedNodeText(node, r'''
Comment
  references
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibrary>::@fragment::package:test/subpart.dart::@docImportPrefix::p
        CommentReferenceComponent
          period: .
          name: B
          element: package:test/b.dart::@class::B
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibrary>::@fragment::package:test/subpart.dart::@docImportPrefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: B
          element: package:test/b.dart::@class::B
          staticType: null
        element: package:test/b.dart::@class::B
        staticType: null
      element: package:test/b.dart::@class::B
    CommentReference
      components
        CommentReferenceComponent
          name: p
          element: <testLibrary>::@fragment::package:test/subpart.dart::@docImportPrefix::p
        CommentReferenceComponent
          period: .
          name: C
          element: package:test/c.dart::@class::C
      expression: PrefixedIdentifier
        prefix: SimpleIdentifier
          token: p
          element: <testLibrary>::@fragment::package:test/subpart.dart::@docImportPrefix::p
          staticType: null
        period: .
        identifier: SimpleIdentifier
          token: C
          element: package:test/c.dart::@class::C
          staticType: null
        element: package:test/c.dart::@class::C
        staticType: null
      element: package:test/c.dart::@class::C
  tokens
    /// [p.B] and [p.C].
''');
  }

  test_docImport_partOf_class_qualified_importPrefix_shadowedByImport() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
class B {}
''');
    var part = getFile('$testPackageLibPath/part.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
import 'a.dart' as p;

part 'part.dart';

p.A? f() => null;
''',
      part: r'''
/// @docImport 'b.dart' as p;
part of 'test.dart';

/// [p.B]
void g() {}
''',
    });

    var node = results[part]!.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: B
      element: <null>
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: p
      element: <testLibraryFragment>::@prefix::p
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: B
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_docImport_partOf_class_unqualified_beforeEnhancedParts() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var part = getFile('$testPackageLibPath/part.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
// %before-language-feature: enhanced-parts
part 'part.dart';
''',
      part: r'''
// %before-language-feature: enhanced-parts
/// @docImport 'a.dart';
//             ^^^^^^^^
// [diag.docImportInPartFile] Doc imports in part files require the 'enhanced-parts' language feature.
part of 'test.dart';

/// [A]
void f() {}
''',
    });

    var node = results[part]!.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <null>
  expression: SimpleIdentifier
    token: A
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_docImport_partOf_class_unqualified_importPreferredOverDocImport() async {
    newFile('$testPackageLibPath/a1.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/a2.dart', r'''
class A {}
''');
    var part = getFile('$testPackageLibPath/part.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
part 'part.dart';
''',
      part: r'''
/// @docImport 'a2.dart';
part of 'test.dart';

import 'a1.dart';

/// [A]
A? f() => null;
''',
    });

    var node = results[part]!.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/a1.dart::@class::A
  expression: SimpleIdentifier
    token: A
    element: package:test/a1.dart::@class::A
    staticType: null
  element: package:test/a1.dart::@class::A
''');
  }

  test_docImport_partOf_class_unqualified_inSubpart() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var part = getFile('$testPackageLibPath/part.dart');
    var subpart = getFile('$testPackageLibPath/subpart.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
part 'part.dart';
''',
      part: r'''
/// @docImport 'a.dart';
part of 'test.dart';

part 'subpart.dart';
''',
      subpart: r'''
part of 'part.dart';

/// [A]
void f() {}
''',
    });

    var node = results[subpart]!.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/a.dart::@class::A
  expression: SimpleIdentifier
    token: A
    element: package:test/a.dart::@class::A
    staticType: null
  element: package:test/a.dart::@class::A
''');
  }

  test_docImport_partOf_class_unqualified_shadowsLibraryDocImport() async {
    newFile('$testPackageLibPath/a1.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/a2.dart', r'''
class A {}
''');
    var part = getFile('$testPackageLibPath/part.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
/// @docImport 'a1.dart';
library;

part 'part.dart';

/// [A]
void f() {}
''',
      part: r'''
/// @docImport 'a2.dart';
part of 'test.dart';

/// [A]
void g() {}
''',
    });

    var node = results[part]!.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/a2.dart::@class::A
  expression: SimpleIdentifier
    token: A
    element: package:test/a2.dart::@class::A
    staticType: null
  element: package:test/a2.dart::@class::A
''');

    node = results[testFile]!.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/a1.dart::@class::A
  expression: SimpleIdentifier
    token: A
    element: package:test/a1.dart::@class::A
    staticType: null
  element: package:test/a1.dart::@class::A
''');
  }

  test_docImport_partOf_class_unqualified_shadowsPartDocImport() async {
    newFile('$testPackageLibPath/a1.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/a2.dart', r'''
class A {}
''');
    var part = getFile('$testPackageLibPath/part.dart');
    var subpart = getFile('$testPackageLibPath/subpart.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
part 'part.dart';
''',
      part: r'''
/// @docImport 'a1.dart';
part of 'test.dart';

part 'subpart.dart';

/// [A]
void f() {}
''',
      subpart: r'''
/// @docImport 'a2.dart';
part of 'part.dart';

/// [A]
void g() {}
''',
    });

    var node = results[subpart]!.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/a2.dart::@class::A
  expression: SimpleIdentifier
    token: A
    element: package:test/a2.dart::@class::A
    staticType: null
  element: package:test/a2.dart::@class::A
''');

    node = results[part]!.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: package:test/a1.dart::@class::A
  expression: SimpleIdentifier
    token: A
    element: package:test/a1.dart::@class::A
    staticType: null
  element: package:test/a1.dart::@class::A
''');
  }

  test_docImport_partOf_class_unqualified_withLibraryDocImport() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
class B {}
''');
    var part = getFile('$testPackageLibPath/part.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
/// @docImport 'a.dart';
library;

part 'part.dart';
''',
      part: r'''
/// @docImport 'b.dart';
part of 'test.dart';

/// [A] and [B].
void f() {}
''',
    });

    var node = results[part]!.findNode.comment('/// [A]');
    assertResolvedNodeText(node, r'''
Comment
  references
    CommentReference
      components
        CommentReferenceComponent
          name: A
          element: package:test/a.dart::@class::A
      expression: SimpleIdentifier
        token: A
        element: package:test/a.dart::@class::A
        staticType: null
      element: package:test/a.dart::@class::A
    CommentReference
      components
        CommentReferenceComponent
          name: B
          element: package:test/b.dart::@class::B
      expression: SimpleIdentifier
        token: B
        element: package:test/b.dart::@class::B
        staticType: null
      element: package:test/b.dart::@class::B
  tokens
    /// [A] and [B].
''');
  }

  test_docImport_partOf_directive_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var part = getFile('$testPackageLibPath/part.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
part 'part.dart';
''',
      part: r'''
/// @docImport 'a.dart' as p;
part of 'test.dart';
''',
    });

    var node = results[part]!.findNode.comment('@docImport');
    assertResolvedNodeText(node, r'''
Comment
  tokens
    /// @docImport 'a.dart' as p;
  docImports
    DocImport
      offset: 4
      import: ImportDirective
        importKeyword: import
        uri: SimpleStringLiteral
          literal: 'a.dart'
        asKeyword: as
        prefixName: p
        semicolon: ;
        prefix: SimpleIdentifier
          token: p
          element: <testLibrary>::@fragment::package:test/part.dart::@docImportPrefix::p
          staticType: null
        libraryImport: LibraryImport
          uri: DirectiveUriWithLibrary
            uri: package:test/a.dart
''');
  }

  test_docImport_partOf_importPrefix_unqualified_extendsLibraryDocImportPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
class B {}
''');
    var part = getFile('$testPackageLibPath/part.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
/// @docImport 'a.dart' as p;
library;

part 'part.dart';

/// [p]
void f() {}
''',
      part: r'''
/// @docImport 'b.dart' as p;
part of 'test.dart';

/// [p]
//   ^
// [diag.ambiguousCommentReferencePrefix] The prefix 'p' can't be used to reference a library, because it's used to import more than one library: 'package:test/a.dart' and 'package:test/b.dart'.
void g() {}
''',
    });

    nodeTextConfiguration.withImportPrefixScopeLibraries = true;

    var libraryNode = results[testFile]!.findNode.singleCommentReference;
    assertResolvedNodeText(libraryNode, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@docImportPrefix::p
        scopeLibraries
          package:test/a.dart
  expression: SimpleIdentifier
    token: p
    element: <testLibraryFragment>::@docImportPrefix::p
      scopeLibraries
        package:test/a.dart
    staticType: null
  element: <testLibraryFragment>::@docImportPrefix::p
    scopeLibraries
      package:test/a.dart
''');

    var partNode = results[part]!.findNode.singleCommentReference;
    assertResolvedNodeText(partNode, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@fragment::package:test/part.dart::@docImportPrefix::p
        scopeLibraries
          package:test/b.dart
          package:test/a.dart
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@fragment::package:test/part.dart::@docImportPrefix::p
      scopeLibraries
        package:test/b.dart
        package:test/a.dart
    staticType: null
  element: <testLibrary>::@fragment::package:test/part.dart::@docImportPrefix::p
    scopeLibraries
      package:test/b.dart
      package:test/a.dart
''');
  }

  test_docImport_typeArguments_class() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T> {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
/// @docImport 'a.dart';
library;

class B {}

/// [A<B>]
void f() {}
''');

    var node = result.findNode.commentReference('A<B>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: package:test/a.dart::@class::A
  expression: SimpleIdentifier
    token: A
    element: package:test/a.dart::@class::A
    staticType: null
  element: package:test/a.dart::@class::A
''');
  }

  test_enum_constructor_named_qualified_preferredOverMethod() async {
    var result = await resolveTestCodeWithDiagnostics('''
enum E {
  v.foo();
  const E.foo();
  void foo() {}
}

/// [E.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: E
      element: <testLibrary>::@enum::E
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@enum::E::@constructor::foo
      lookupInterface: <testLibrary>::@enum::E
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: <testLibrary>::@enum::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@enum::E::@constructor::foo
      staticType: null
    element: <testLibrary>::@enum::E::@constructor::foo
    staticType: null
  element: <testLibrary>::@enum::E::@constructor::foo
''');
  }

  test_enum_instanceGetter_qualified_inherited() async {
    var result = await resolveTestCodeWithDiagnostics('''
enum E { v }

/// [E.index]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: E
      element: <testLibrary>::@enum::E
    CommentReferenceComponent
      period: .
      name: index
      element: dart:core::@class::Enum::@getter::index
      lookupInterface: <testLibrary>::@enum::E
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: <testLibrary>::@enum::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: index
      element: dart:core::@class::Enum::@getter::index
      staticType: null
    element: dart:core::@class::Enum::@getter::index
    staticType: null
  element: dart:core::@class::Enum::@getter::index
''');
  }

  test_enum_instanceGetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
enum E {
  v;

  int get foo => 0;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@enum::E::@getter::foo
      lookupInterface: <testLibrary>::@enum::E
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@enum::E::@getter::foo
    staticType: null
  element: <testLibrary>::@enum::E::@getter::foo
''');
  }

  test_enum_instanceMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
enum E {
  v;

  void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@enum::E::@method::foo
      lookupInterface: <testLibrary>::@enum::E
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@enum::E::@method::foo
    staticType: null
  element: <testLibrary>::@enum::E::@method::foo
''');
  }

  test_enum_instanceSetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
enum E {
  v;

  set foo(int value) {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@enum::E::@setter::foo
      lookupInterface: <testLibrary>::@enum::E
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@enum::E::@setter::foo
    staticType: null
  element: <testLibrary>::@enum::E::@setter::foo
''');
  }

  test_enum_member_extensionGetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
enum E {
  v;

  /// [name]
  void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: name
      element: dart:core::@extension::EnumName::@getter::name
  expression: SimpleIdentifier
    token: name
    element: dart:core::@extension::EnumName::@getter::name
    staticType: null
  element: dart:core::@extension::EnumName::@getter::name
''');
  }

  test_enum_operator_index_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
enum A {
  v;
  int operator [](int index) => 0;
}

/// [A.[]]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@enum::A
    CommentReferenceComponent
      period: .
      name: []
      element: <testLibrary>::@enum::A::@method::[]
      lookupInterface: <testLibrary>::@enum::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@enum::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: []
      element: <testLibrary>::@enum::A::@method::[]
      staticType: null
    element: <testLibrary>::@enum::A::@method::[]
    staticType: null
  element: <testLibrary>::@enum::A::@method::[]
''');
  }

  test_enum_staticGetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
enum E {
  v;

  static int get foo => 0;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@enum::E::@getter::foo
      lookupInterface: <testLibrary>::@enum::E
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@enum::E::@getter::foo
    staticType: null
  element: <testLibrary>::@enum::E::@getter::foo
''');
  }

  test_enum_staticMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
enum E {
  v;

  static void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@enum::E::@method::foo
      lookupInterface: <testLibrary>::@enum::E
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@enum::E::@method::foo
    staticType: null
  element: <testLibrary>::@enum::E::@method::foo
''');
  }

  test_enum_staticSetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
enum E {
  v;

  static set foo(int value) {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@enum::E::@setter::foo
      lookupInterface: <testLibrary>::@enum::E
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@enum::E::@setter::foo
    staticType: null
  element: <testLibrary>::@enum::E::@setter::foo
''');
  }

  test_extension_extendedType_instanceGetter_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  int get foo => 0;
}

/// [A.foo]
extension E on A {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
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

  test_extension_extendedType_instanceGetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  int get foo => 0;
}

/// [foo]
extension E on A {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@getter::foo
    staticType: null
  element: <testLibrary>::@class::A::@getter::foo
''');
  }

  test_extension_extendedType_instanceGetter_unqualified_inherited() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  int get foo => 0;
}

class B extends A {}

/// [foo]
extension E on B {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::B
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@getter::foo
    staticType: null
  element: <testLibrary>::@class::A::@getter::foo
''');
  }

  test_extension_extendedTypeParameter_instanceGetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  int get foo => 0;
}

/// [foo]
extension E<T extends A> on T {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@getter::foo
    staticType: null
  element: <testLibrary>::@class::A::@getter::foo
''');
  }

  test_extension_instanceGetter_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int {
  int get foo => 0;
}

/// [E.foo]
void f() {}
''');

    var node = result.findNode.commentReference('E.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: E
      element: <testLibrary>::@extension::E
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extension::E::@getter::foo
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: <testLibrary>::@extension::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extension::E::@getter::foo
      staticType: null
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: null
  element: <testLibrary>::@extension::E::@getter::foo
''');
  }

  test_extension_instanceGetter_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
extension E on int {
  int get foo => 0;
}

/// [self.E.foo]
void f() {}
''');

    var node = result.findNode.commentReference('foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: E
      element: <testLibrary>::@extension::E
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extension::E::@getter::foo
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: E
        element: <testLibrary>::@extension::E
        staticType: null
      element: <testLibrary>::@extension::E
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extension::E::@getter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@extension::E::@getter::foo
''');
  }

  test_extension_instanceGetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
extension E on int {
  int get foo => 0;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extension::E::@getter::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: null
  element: <testLibrary>::@extension::E::@getter::foo
''');
  }

  test_extension_instanceGetter_unqualified_preferredOverExtendedType() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  int get foo => 0;
}

/// [foo]
extension E on A {
  int get foo => 0;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extension::E::@getter::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: null
  element: <testLibrary>::@extension::E::@getter::foo
''');
  }

  test_extension_instanceMethod_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int {
  void foo() {}
}

/// [E.foo]
void f() {}
''');

    var node = result.findNode.commentReference('E.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: E
      element: <testLibrary>::@extension::E
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extension::E::@method::foo
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: <testLibrary>::@extension::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extension::E::@method::foo
      staticType: null
    element: <testLibrary>::@extension::E::@method::foo
    staticType: null
  element: <testLibrary>::@extension::E::@method::foo
''');
  }

  test_extension_instanceMethod_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
extension E on int {
  void foo() {}
}

/// [self.E.foo]
void f() {}
''');

    var node = result.findNode.commentReference('E.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: E
      element: <testLibrary>::@extension::E
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extension::E::@method::foo
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: E
        element: <testLibrary>::@extension::E
        staticType: null
      element: <testLibrary>::@extension::E
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extension::E::@method::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@extension::E::@method::foo
''');
  }

  test_extension_instanceMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
extension E on int {
  void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extension::E::@method::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@method::foo
    staticType: null
  element: <testLibrary>::@extension::E::@method::foo
''');
  }

  test_extension_instanceSetter_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int {
  set foo(int _) {}
}

/// [E.foo]
void f() {}
''');

    var node = result.findNode.commentReference('E.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: E
      element: <testLibrary>::@extension::E
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extension::E::@setter::foo
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: <testLibrary>::@extension::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extension::E::@setter::foo
      staticType: null
    element: <testLibrary>::@extension::E::@setter::foo
    staticType: null
  element: <testLibrary>::@extension::E::@setter::foo
''');
  }

  test_extension_instanceSetter_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
extension E on int {
  set foo(int value) {}
}

/// [self.E.foo]
void f() {}
''');

    var node = result.findNode.commentReference('E.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: E
      element: <testLibrary>::@extension::E
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extension::E::@setter::foo
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: E
        element: <testLibrary>::@extension::E
        staticType: null
      element: <testLibrary>::@extension::E
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extension::E::@setter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@extension::E::@setter::foo
''');
  }

  test_extension_instanceSetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
extension E on int {
  set foo(int value) {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extension::E::@setter::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@setter::foo
    staticType: null
  element: <testLibrary>::@extension::E::@setter::foo
''');
  }

  test_extension_invalid_extendedFunctionType_instanceMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [toString]
extension E on void Function() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: toString
      element: <null>
  expression: SimpleIdentifier
    token: toString
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_extension_member_extendedType_instanceGetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  int get foo => 0;
}

extension E on A {
  /// [foo]
  void bar() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@getter::foo
    staticType: null
  element: <testLibrary>::@class::A::@getter::foo
''');
  }

  test_extension_member_extendedTypeParameter_instanceGetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  int get foo => 0;
}

extension E<T extends A> on T {
  /// [foo]
  void bar() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::A::@getter::foo
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@getter::foo
    staticType: null
  element: <testLibrary>::@class::A::@getter::foo
''');
  }

  test_extension_operator_index_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension A on int {
  int operator [](int index) => 0;
}

/// [A.[]]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@extension::A
    CommentReferenceComponent
      period: .
      name: []
      element: <testLibrary>::@extension::A::@method::[]
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@extension::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: []
      element: <testLibrary>::@extension::A::@method::[]
      staticType: null
    element: <testLibrary>::@extension::A::@method::[]
    staticType: null
  element: <testLibrary>::@extension::A::@method::[]
''');
  }

  test_extension_staticGetter_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int {
  static int get foo => 0;
}

/// [E.foo]
void f() {}
''');

    var node = result.findNode.commentReference('E.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: E
      element: <testLibrary>::@extension::E
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extension::E::@getter::foo
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: <testLibrary>::@extension::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extension::E::@getter::foo
      staticType: null
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: null
  element: <testLibrary>::@extension::E::@getter::foo
''');
  }

  test_extension_staticGetter_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
extension E on int {
  static int get foo => 0;
}

/// [self.E.foo]
void f() {}
''');

    var node = result.findNode.commentReference('E.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: E
      element: <testLibrary>::@extension::E
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extension::E::@getter::foo
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: E
        element: <testLibrary>::@extension::E
        staticType: null
      element: <testLibrary>::@extension::E
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extension::E::@getter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@extension::E::@getter::foo
''');
  }

  test_extension_staticGetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
extension E on int {
  static int get foo => 0;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extension::E::@getter::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@getter::foo
    staticType: null
  element: <testLibrary>::@extension::E::@getter::foo
''');
  }

  test_extension_staticMethod_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int {
  static void foo() {}
}

/// [E.foo]
void f() {}
''');

    var node = result.findNode.commentReference('E.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: E
      element: <testLibrary>::@extension::E
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extension::E::@method::foo
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: <testLibrary>::@extension::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extension::E::@method::foo
      staticType: null
    element: <testLibrary>::@extension::E::@method::foo
    staticType: null
  element: <testLibrary>::@extension::E::@method::foo
''');
  }

  test_extension_staticMethod_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
extension E on int {
  static void foo() {}
}

/// [self.E.foo]
void f() {}
''');

    var node = result.findNode.commentReference('E.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: E
      element: <testLibrary>::@extension::E
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extension::E::@method::foo
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: E
        element: <testLibrary>::@extension::E
        staticType: null
      element: <testLibrary>::@extension::E
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extension::E::@method::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@extension::E::@method::foo
''');
  }

  test_extension_staticMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
extension E on int {
  static void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extension::E::@method::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@method::foo
    staticType: null
  element: <testLibrary>::@extension::E::@method::foo
''');
  }

  test_extension_staticSetter_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension E on int {
  static set foo(int _) {}
}

/// [E.foo]
void f() {}
''');

    var node = result.findNode.commentReference('E.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: E
      element: <testLibrary>::@extension::E
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extension::E::@setter::foo
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: E
      element: <testLibrary>::@extension::E
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extension::E::@setter::foo
      staticType: null
    element: <testLibrary>::@extension::E::@setter::foo
    staticType: null
  element: <testLibrary>::@extension::E::@setter::foo
''');
  }

  test_extension_staticSetter_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
extension E on int {
  static set foo(int value) {}
}

/// [self.E.foo]
void f() {}
''');

    var node = result.findNode.commentReference('E.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: E
      element: <testLibrary>::@extension::E
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extension::E::@setter::foo
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: E
        element: <testLibrary>::@extension::E
        staticType: null
      element: <testLibrary>::@extension::E
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extension::E::@setter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@extension::E::@setter::foo
''');
  }

  test_extension_staticSetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
extension E on int {
  static set foo(int value) {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extension::E::@setter::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@setter::foo
    staticType: null
  element: <testLibrary>::@extension::E::@setter::foo
''');
  }

  test_extensionType_constructor_named_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {
  A.named(this.it);
}

/// [A.named]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: named
      element: <testLibrary>::@extensionType::A::@constructor::named
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PrefixedIdentifier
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
  element: <testLibrary>::@extensionType::A::@constructor::named
''');
  }

  test_extensionType_constructor_named_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
extension type A(int it) {
  A.named(this.it);
}

/// [self.A.named]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: named
      element: <testLibrary>::@extensionType::A::@constructor::named
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@extensionType::A
        staticType: null
      element: <testLibrary>::@extensionType::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: named
      element: <testLibrary>::@extensionType::A::@constructor::named
      staticType: null
    staticType: null
  element: <testLibrary>::@extensionType::A::@constructor::named
''');
  }

  test_extensionType_constructor_named_qualified_importPrefix_preferredOverMethod() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as p;
extension type A(int it) {
  A.foo(this.it);
  void foo() {}
}

/// [p.A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::A::@constructor::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@extensionType::A
        staticType: null
      element: <testLibrary>::@extensionType::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::A::@constructor::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@extensionType::A::@constructor::foo
''');
  }

  test_extensionType_constructor_named_qualified_preferredOverMethod() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {
  A.foo(this.it);
  void foo() {}
}

/// [A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::A::@constructor::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@extensionType::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::A::@constructor::foo
      staticType: null
    element: <testLibrary>::@extensionType::A::@constructor::foo
    staticType: null
  element: <testLibrary>::@extensionType::A::@constructor::foo
''');
  }

  test_extensionType_constructor_unnamed_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {}

/// [A.new]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: new
      element: <testLibrary>::@extensionType::A::@constructor::new
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@extensionType::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: new
      element: <testLibrary>::@extensionType::A::@constructor::new
      staticType: null
    element: <testLibrary>::@extensionType::A::@constructor::new
    staticType: null
  element: <testLibrary>::@extensionType::A::@constructor::new
''');
  }

  test_extensionType_constructor_unnamed_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
extension type A(int it) {}

/// [self.A.new]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: new
      element: <testLibrary>::@extensionType::A::@constructor::new
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@extensionType::A
        staticType: null
      element: <testLibrary>::@extensionType::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: new
      element: <testLibrary>::@extensionType::A::@constructor::new
      staticType: null
    staticType: null
  element: <testLibrary>::@extensionType::A::@constructor::new
''');
  }

  test_extensionType_instanceGetter_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {
  int get foo => 0;
}

/// [A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::A::@getter::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@extensionType::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::A::@getter::foo
      staticType: null
    element: <testLibrary>::@extensionType::A::@getter::foo
    staticType: null
  element: <testLibrary>::@extensionType::A::@getter::foo
''');
  }

  test_extensionType_instanceGetter_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
extension type A(int it) {
  int get foo => 0;
}

/// [self.A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::A::@getter::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@extensionType::A
        staticType: null
      element: <testLibrary>::@extensionType::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::A::@getter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@extensionType::A::@getter::foo
''');
  }

  test_extensionType_instanceGetter_qualified_importPrefix_onTypedef() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
extension type A(int it) {
  int get foo => 0;
}
typedef B = A;

/// [self.B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: B
      element: <testLibrary>::@typeAlias::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::A::@getter::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: B
        element: <testLibrary>::@typeAlias::B
        staticType: null
      element: <testLibrary>::@typeAlias::B
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::A::@getter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@extensionType::A::@getter::foo
''');
  }

  test_extensionType_instanceGetter_qualified_onTypedef() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {
  int get foo => 0;
}
typedef B = A;

/// [B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@typeAlias::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::A::@getter::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@typeAlias::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::A::@getter::foo
      staticType: null
    element: <testLibrary>::@extensionType::A::@getter::foo
    staticType: null
  element: <testLibrary>::@extensionType::A::@getter::foo
''');
  }

  test_extensionType_instanceGetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
extension type A(int it) {
  int get foo => 0;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extensionType::A::@getter::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extensionType::A::@getter::foo
    staticType: null
  element: <testLibrary>::@extensionType::A::@getter::foo
''');
  }

  test_extensionType_instanceMethod_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {
  void foo() {}
}

/// [A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::A::@method::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@extensionType::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::A::@method::foo
      staticType: null
    element: <testLibrary>::@extensionType::A::@method::foo
    staticType: null
  element: <testLibrary>::@extensionType::A::@method::foo
''');
  }

  test_extensionType_instanceMethod_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
extension type A(int it) {
  void foo() {}
}

/// [self.A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::A::@method::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@extensionType::A
        staticType: null
      element: <testLibrary>::@extensionType::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::A::@method::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@extensionType::A::@method::foo
''');
  }

  test_extensionType_instanceMethod_qualified_inherited() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) implements B {}
extension type B(int it) {
  void foo() {}
}

/// [A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::B::@method::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@extensionType::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::B::@method::foo
      staticType: null
    element: <testLibrary>::@extensionType::B::@method::foo
    staticType: null
  element: <testLibrary>::@extensionType::B::@method::foo
''');
  }

  test_extensionType_instanceMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
extension type A(int it) {
  void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extensionType::A::@method::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extensionType::A::@method::foo
    staticType: null
  element: <testLibrary>::@extensionType::A::@method::foo
''');
  }

  test_extensionType_instanceSetter_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {
  set foo(int value) {}
}

/// [A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::A::@setter::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@extensionType::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::A::@setter::foo
      staticType: null
    element: <testLibrary>::@extensionType::A::@setter::foo
    staticType: null
  element: <testLibrary>::@extensionType::A::@setter::foo
''');
  }

  test_extensionType_instanceSetter_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
extension type A(int it) {
  set foo(int value) {}
}

/// [self.A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::A::@setter::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@extensionType::A
        staticType: null
      element: <testLibrary>::@extensionType::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::A::@setter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@extensionType::A::@setter::foo
''');
  }

  test_extensionType_instanceSetter_qualified_importPrefix_inherited() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as p;
extension type A(int it) {
  set foo(int value) {}
}
extension type B(int it) implements A {}

/// [p.B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: B
      element: <testLibrary>::@extensionType::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::A::@setter::foo
      lookupInterface: <testLibrary>::@extensionType::B
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: B
        element: <testLibrary>::@extensionType::B
        staticType: null
      element: <testLibrary>::@extensionType::B
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::A::@setter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@extensionType::A::@setter::foo
''');
  }

  test_extensionType_instanceSetter_qualified_inherited() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {
  set foo(int value) {}
}
extension type B(int it) implements A {}

/// [B.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@extensionType::B
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::A::@setter::foo
      lookupInterface: <testLibrary>::@extensionType::B
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@extensionType::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::A::@setter::foo
      staticType: null
    element: <testLibrary>::@extensionType::A::@setter::foo
    staticType: null
  element: <testLibrary>::@extensionType::A::@setter::foo
''');
  }

  test_extensionType_instanceSetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
extension type A(int it) {
  set foo(int value) {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extensionType::A::@setter::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extensionType::A::@setter::foo
    staticType: null
  element: <testLibrary>::@extensionType::A::@setter::foo
''');
  }

  test_extensionType_operator_index_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {
  int operator [](int index) => 0;
}

/// [A.[]]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: []
      element: <testLibrary>::@extensionType::A::@method::[]
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@extensionType::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: []
      element: <testLibrary>::@extensionType::A::@method::[]
      staticType: null
    element: <testLibrary>::@extensionType::A::@method::[]
    staticType: null
  element: <testLibrary>::@extensionType::A::@method::[]
''');
  }

  test_extensionType_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
extension type A(int it) {}

/// [self.A]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@extensionType::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: self
      element: <testLibraryFragment>::@prefix::self
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: A
      element: <testLibrary>::@extensionType::A
      staticType: null
    element: <testLibrary>::@extensionType::A
    staticType: null
  element: <testLibrary>::@extensionType::A
''');
  }

  test_extensionType_representation_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {}

/// [A.it]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: it
      element: <testLibrary>::@extensionType::A::@getter::it
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@extensionType::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: it
      element: <testLibrary>::@extensionType::A::@getter::it
      staticType: null
    element: <testLibrary>::@extensionType::A::@getter::it
    staticType: null
  element: <testLibrary>::@extensionType::A::@getter::it
''');
  }

  test_extensionType_representation_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
extension type A(int it) {}

/// [self.A.it]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: it
      element: <testLibrary>::@extensionType::A::@getter::it
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@extensionType::A
        staticType: null
      element: <testLibrary>::@extensionType::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: it
      element: <testLibrary>::@extensionType::A::@getter::it
      staticType: null
    staticType: null
  element: <testLibrary>::@extensionType::A::@getter::it
''');
  }

  test_extensionType_staticGetter_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {
  static int get foo => 0;
}

/// [A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::A::@getter::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@extensionType::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::A::@getter::foo
      staticType: null
    element: <testLibrary>::@extensionType::A::@getter::foo
    staticType: null
  element: <testLibrary>::@extensionType::A::@getter::foo
''');
  }

  test_extensionType_staticGetter_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
extension type A(int it) {
  static int get foo => 0;
}

/// [self.A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::A::@getter::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@extensionType::A
        staticType: null
      element: <testLibrary>::@extensionType::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::A::@getter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@extensionType::A::@getter::foo
''');
  }

  test_extensionType_staticGetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
extension type A(int it) {
  static int get foo => 0;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extensionType::A::@getter::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extensionType::A::@getter::foo
    staticType: null
  element: <testLibrary>::@extensionType::A::@getter::foo
''');
  }

  test_extensionType_staticMethod_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {
  static void foo() {}
}

/// [A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::A::@method::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@extensionType::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::A::@method::foo
      staticType: null
    element: <testLibrary>::@extensionType::A::@method::foo
    staticType: null
  element: <testLibrary>::@extensionType::A::@method::foo
''');
  }

  test_extensionType_staticMethod_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
extension type A(int it) {
  static void foo() {}
}

/// [self.A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::A::@method::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@extensionType::A
        staticType: null
      element: <testLibrary>::@extensionType::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::A::@method::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@extensionType::A::@method::foo
''');
  }

  test_extensionType_staticMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
extension type A(int it) {
  static void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extensionType::A::@method::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extensionType::A::@method::foo
    staticType: null
  element: <testLibrary>::@extensionType::A::@method::foo
''');
  }

  test_extensionType_staticSetter_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {
  static set foo(int value) {}
}

/// [A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::A::@setter::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@extensionType::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::A::@setter::foo
      staticType: null
    element: <testLibrary>::@extensionType::A::@setter::foo
    staticType: null
  element: <testLibrary>::@extensionType::A::@setter::foo
''');
  }

  test_extensionType_staticSetter_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as self;
extension type A(int it) {
  static set foo(int value) {}
}

/// [self.A.foo]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: self
      element: <testLibraryFragment>::@prefix::self
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@extensionType::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@extensionType::A::@setter::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: self
        element: <testLibraryFragment>::@prefix::self
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@extensionType::A
        staticType: null
      element: <testLibrary>::@extensionType::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@extensionType::A::@setter::foo
      staticType: null
    staticType: null
  element: <testLibrary>::@extensionType::A::@setter::foo
''');
  }

  test_extensionType_staticSetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
extension type A(int it) {
  static set foo(int value) {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extensionType::A::@setter::foo
      lookupInterface: <testLibrary>::@extensionType::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extensionType::A::@setter::foo
    staticType: null
  element: <testLibrary>::@extensionType::A::@setter::foo
''');
  }

  test_extensionType_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
extension type A(int it) {}

/// [A]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@extensionType::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@extensionType::A
    staticType: null
  element: <testLibrary>::@extensionType::A
''');
  }

  test_importPrefix_unqualified() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

/// [p]
void f() {}
''');

    nodeTextConfiguration.withImportPrefixScopeLibraries = true;

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
        scopeLibraries
          package:test/a.dart
  expression: SimpleIdentifier
    token: p
    element: <testLibraryFragment>::@prefix::p
      scopeLibraries
        package:test/a.dart
    staticType: null
  element: <testLibraryFragment>::@prefix::p
    scopeLibraries
      package:test/a.dart
''');
  }

  test_importPrefix_unqualified_shared() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
class B {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;
import 'b.dart' as p;

/// [p]
//   ^
// [diag.ambiguousCommentReferencePrefix] The prefix 'p' can't be used to reference a library, because it's used to import more than one library: 'package:test/a.dart' and 'package:test/b.dart'.
void f(p.A a, p.B b) {}
''');

    nodeTextConfiguration.withImportPrefixScopeLibraries = true;

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
        scopeLibraries
          package:test/a.dart
          package:test/b.dart
  expression: SimpleIdentifier
    token: p
    element: <testLibraryFragment>::@prefix::p
      scopeLibraries
        package:test/a.dart
        package:test/b.dart
    staticType: null
  element: <testLibraryFragment>::@prefix::p
    scopeLibraries
      package:test/a.dart
      package:test/b.dart
''');
  }

  test_mixin_instanceGetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
mixin M {
  int get foo => 0;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@mixin::M::@getter::foo
      lookupInterface: <testLibrary>::@mixin::M
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@mixin::M::@getter::foo
    staticType: null
  element: <testLibrary>::@mixin::M::@getter::foo
''');
  }

  test_mixin_instanceMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
mixin M {
  void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@mixin::M::@method::foo
      lookupInterface: <testLibrary>::@mixin::M
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@mixin::M::@method::foo
    staticType: null
  element: <testLibrary>::@mixin::M::@method::foo
''');
  }

  test_mixin_instanceMethod_unqualified_superclassConstraint() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  void foo() {}
}

mixin M on A {
  /// [foo]
  void bar() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@mixin::M
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: null
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_mixin_instanceSetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
mixin M {
  set foo(int value) {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@mixin::M::@setter::foo
      lookupInterface: <testLibrary>::@mixin::M
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@mixin::M::@setter::foo
    staticType: null
  element: <testLibrary>::@mixin::M::@setter::foo
''');
  }

  test_mixin_operator_index_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
mixin A {
  int operator [](int index) => 0;
}

/// [A.[]]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@mixin::A
    CommentReferenceComponent
      period: .
      name: []
      element: <testLibrary>::@mixin::A::@method::[]
      lookupInterface: <testLibrary>::@mixin::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@mixin::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: []
      element: <testLibrary>::@mixin::A::@method::[]
      staticType: null
    element: <testLibrary>::@mixin::A::@method::[]
    staticType: null
  element: <testLibrary>::@mixin::A::@method::[]
''');
  }

  test_mixin_staticGetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
mixin M {
  static int get foo => 0;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@mixin::M::@getter::foo
      lookupInterface: <testLibrary>::@mixin::M
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@mixin::M::@getter::foo
    staticType: null
  element: <testLibrary>::@mixin::M::@getter::foo
''');
  }

  test_mixin_staticMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
mixin M {
  static void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@mixin::M::@method::foo
      lookupInterface: <testLibrary>::@mixin::M
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@mixin::M::@method::foo
    staticType: null
  element: <testLibrary>::@mixin::M::@method::foo
''');
  }

  test_mixin_staticSetter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [foo]
mixin M {
  static set foo(int value) {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@mixin::M::@setter::foo
      lookupInterface: <testLibrary>::@mixin::M
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@mixin::M::@setter::foo
    staticType: null
  element: <testLibrary>::@mixin::M::@setter::foo
''');
  }

  test_newKeyword() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A();
  A.named();
}

/// [new A] or [new A.named]
main() {}
''');

    var node = result.findNode.comment('[new A]');
    assertResolvedNodeText(node, r'''
Comment
  tokens
    /// [new A] or [new A.named]
''');
  }

  test_newKeyword_missingConstructor() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  A.named();
}

/// [new A]
void f() {}
''');
    var node = result.findNode.comment('[new A]');
    assertResolvedNodeText(node, r'''
Comment
  tokens
    /// [new A]
''');
  }

  test_newKeyword_unresolved() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [new Missing]
void f() {}
''');
    var node = result.findNode.comment('[new Missing]');
    assertResolvedNodeText(node, r'''
Comment
  tokens
    /// [new Missing]
''');
  }

  test_onDeclaringFormalParameter_otherFormalParameter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A(
  /// [q]
  final int p,
  int q,
);
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: q
      element: <null>
  expression: SimpleIdentifier
    token: q
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_onDeclaringFormalParameter_self_inEnum_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E(
  /// [p]
  final int p,
) {
  v(0);
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@enum::E::@getter::p
      lookupInterface: <testLibrary>::@enum::E
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@enum::E::@getter::p
    staticType: null
  element: <testLibrary>::@enum::E::@getter::p
''');
  }

  test_onDeclaringFormalParameter_self_inExtensionType_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A(
  /// [p]
  int p,
) {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@extensionType::A::@getter::p
      lookupInterface: <testLibrary>::@extensionType::A
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@extensionType::A::@getter::p
    staticType: null
  element: <testLibrary>::@extensionType::A::@getter::p
''');
  }

  test_onDeclaringFormalParameter_self_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A(
  /// [p]
  final int p,
);
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@class::A::@getter::p
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@class::A::@getter::p
    staticType: null
  element: <testLibrary>::@class::A::@getter::p
''');
  }

  test_onFieldFormalParameter_unqualified() async {
    // TODO(scheglov): add tests for references to nested formal parameters
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  final int f;
  A({
    /// [int]
    required this.f,
  });
}
''');

    var node = result.findNode.commentReference('int]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: int
      element: dart:core::@class::int
  expression: SimpleIdentifier
    token: int
    element: dart:core::@class::int
    staticType: null
  element: dart:core::@class::int
''');
  }

  test_onFunctionTypedFormalParameter_self_unqualified() async {
    // TODO(scheglov): add tests for references to nested formal parameters
    var result = await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
/// [bar]
void f(int bar()) {}
''');

    var node = result.findNode.commentReference('bar]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: bar
      element: <testLibrary>::@function::f::@formalParameter::bar
  expression: SimpleIdentifier
    token: bar
    element: <testLibrary>::@function::f::@formalParameter::bar
    staticType: null
  element: <testLibrary>::@function::f::@formalParameter::bar
''');
  }

  test_onFunctionTypedFormalParameter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
// %before-language-feature: remove-old-function-syntax
void f(
  /// [int]
  void g(int a),
) {}
''');

    var node = result.findNode.commentReference('int]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: int
      element: dart:core::@class::int
  expression: SimpleIdentifier
    token: int
    element: dart:core::@class::int
    staticType: null
  element: dart:core::@class::int
''');
  }

  test_onSimpleFormalParameter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(
  /// [int]
  int x,
) {}
''');

    var node = result.findNode.commentReference('int]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: int
      element: dart:core::@class::int
  expression: SimpleIdentifier
    token: int
    element: dart:core::@class::int
    staticType: null
  element: dart:core::@class::int
''');
  }

  test_onSuperFormalParameter_unqualified() async {
    // TODO(scheglov): add tests for references to nested formal parameters
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A({required int f});
}

class B extends A {
  B({
    /// [int]
    required super.f,
  });
}
''');

    var node = result.findNode.commentReference('int]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: int
      element: dart:core::@class::int
  expression: SimpleIdentifier
    token: int
    element: dart:core::@class::int
    staticType: null
  element: dart:core::@class::int
''');
  }

  test_operator_gt_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  bool operator >(A other) => true;
}

/// [A.>]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: >
      element: <testLibrary>::@class::A::@method::>
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: >
      element: <testLibrary>::@class::A::@method::>
      staticType: null
    element: <testLibrary>::@class::A::@method::>
    staticType: null
  element: <testLibrary>::@class::A::@method::>
''');
  }

  test_operator_gt_qualified_onlyGtEq() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  bool operator >=(A other) => true;
}

/// [A.>]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: >
      element: <null>
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: >
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_operator_index_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  int operator [](int index) => 0;
}

/// [A.[]]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: []
      element: <testLibrary>::@class::A::@method::[]
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: []
      element: <testLibrary>::@class::A::@method::[]
      staticType: null
    element: <testLibrary>::@class::A::@method::[]
    staticType: null
  element: <testLibrary>::@class::A::@method::[]
''');
  }

  test_operator_index_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as p;
class A {
  int operator [](int index) => 0;
}

/// [p.A.[]]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: []
      element: <testLibrary>::@class::A::@method::[]
      lookupInterface: <testLibrary>::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@class::A
        staticType: null
      element: <testLibrary>::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: []
      element: <testLibrary>::@class::A::@method::[]
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@method::[]
''');
  }

  test_operator_index_qualified_importPrefix_onlyIndexEq() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as p;
class A {
  void operator []=(int index, int value) {}
}

/// [p.A.[]]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: []
      element: <null>
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@class::A
        staticType: null
      element: <testLibrary>::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: []
      element: <null>
      staticType: null
    staticType: null
  element: <null>
''');
  }

  test_operator_index_qualified_inherited() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  int operator [](int index) => 0;
}

class B extends A {}

/// [B.[]]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: []
      element: <testLibrary>::@class::A::@method::[]
      lookupInterface: <testLibrary>::@class::B
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@class::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: []
      element: <testLibrary>::@class::A::@method::[]
      staticType: null
    element: <testLibrary>::@class::A::@method::[]
    staticType: null
  element: <testLibrary>::@class::A::@method::[]
''');
  }

  test_operator_index_qualified_inherited_onlyIndexEq() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  void operator []=(int index, int value) {}
}

class B extends A {}

/// [B.[]]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: []
      element: <null>
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@class::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: []
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_operator_index_qualified_onlyIndexEq() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  void operator []=(int index, int value) {}
}

/// [A.[]]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: []
      element: <null>
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: []
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_operator_index_qualified_withKeyword() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  int operator [](int index) => 0;
}

/// [A.operator []]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      operatorKeyword: operator
      name: []
      element: <testLibrary>::@class::A::@method::[]
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: []
      element: <testLibrary>::@class::A::@method::[]
      staticType: null
    element: <testLibrary>::@class::A::@method::[]
    staticType: null
  element: <testLibrary>::@class::A::@method::[]
''');
  }

  test_operator_index_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [[]]
class A {
  int operator [](int index) => 0;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: []
      element: <testLibrary>::@class::A::@method::[]
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: []
    element: <testLibrary>::@class::A::@method::[]
    staticType: null
  element: <testLibrary>::@class::A::@method::[]
''');
  }

  test_operator_index_unqualified_onlyIndexEq() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [[]]
class A {
  void operator []=(int index, int value) {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: []
      element: <null>
  expression: SimpleIdentifier
    token: []
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_operator_index_unqualified_withKeyword() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [operator []]
class A {
  int operator [](int index) => 0;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      operatorKeyword: operator
      name: []
      element: <testLibrary>::@class::A::@method::[]
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: []
    element: <testLibrary>::@class::A::@method::[]
    staticType: null
  element: <testLibrary>::@class::A::@method::[]
''');
  }

  test_operator_indexEq_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  void operator []=(int index, int value) {}
}

/// [A.[]=]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: []=
      element: <testLibrary>::@class::A::@method::[]=
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: []=
      element: <testLibrary>::@class::A::@method::[]=
      staticType: null
    element: <testLibrary>::@class::A::@method::[]=
    staticType: null
  element: <testLibrary>::@class::A::@method::[]=
''');
  }

  test_operator_indexEq_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as p;
class A {
  void operator []=(int index, int value) {}
}

/// [p.A.[]=]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: []=
      element: <testLibrary>::@class::A::@method::[]=
      lookupInterface: <testLibrary>::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@class::A
        staticType: null
      element: <testLibrary>::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: []=
      element: <testLibrary>::@class::A::@method::[]=
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@method::[]=
''');
  }

  test_operator_indexEq_qualified_withKeyword() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  void operator []=(int index, int value) {}
}

/// [A.operator []=]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      operatorKeyword: operator
      name: []=
      element: <testLibrary>::@class::A::@method::[]=
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: []=
      element: <testLibrary>::@class::A::@method::[]=
      staticType: null
    element: <testLibrary>::@class::A::@method::[]=
    staticType: null
  element: <testLibrary>::@class::A::@method::[]=
''');
  }

  test_operator_indexEq_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [[]=]
class A {
  void operator []=(int index, int value) {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: []=
      element: <testLibrary>::@class::A::@method::[]=
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: []=
    element: <testLibrary>::@class::A::@method::[]=
    staticType: null
  element: <testLibrary>::@class::A::@method::[]=
''');
  }

  test_operator_indexEq_unqualified_withKeyword() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [operator []=]
class A {
  void operator []=(int index, int value) {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      operatorKeyword: operator
      name: []=
      element: <testLibrary>::@class::A::@method::[]=
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: []=
    element: <testLibrary>::@class::A::@method::[]=
    staticType: null
  element: <testLibrary>::@class::A::@method::[]=
''');
  }

  test_operator_lt_qualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  bool operator <(A other) => true;
}

/// [A.<]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: <
      element: <testLibrary>::@class::A::@method::<
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: <
      element: <testLibrary>::@class::A::@method::<
      staticType: null
    element: <testLibrary>::@class::A::@method::<
    staticType: null
  element: <testLibrary>::@class::A::@method::<
''');
  }

  test_operator_lt_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as p;
class A {
  bool operator <(A other) => true;
}

/// [p.A.<]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: <
      element: <testLibrary>::@class::A::@method::<
      lookupInterface: <testLibrary>::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@class::A
        staticType: null
      element: <testLibrary>::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: <
      element: <testLibrary>::@class::A::@method::<
      staticType: null
    staticType: null
  element: <testLibrary>::@class::A::@method::<
''');
  }

  test_operator_lt_qualified_importPrefix_onlyLtEq() async {
    var result = await resolveTestCodeWithDiagnostics('''
import '' as p;
class A {
  bool operator <=(A other) => true;
}

/// [p.A.<]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: <
      element: <null>
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@class::A
        staticType: null
      element: <testLibrary>::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: <
      element: <null>
      staticType: null
    staticType: null
  element: <null>
''');
  }

  test_operator_lt_qualified_inherited() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  bool operator <(A other) => true;
}

class B extends A {}

/// [B.<]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: <
      element: <testLibrary>::@class::A::@method::<
      lookupInterface: <testLibrary>::@class::B
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@class::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: <
      element: <testLibrary>::@class::A::@method::<
      staticType: null
    element: <testLibrary>::@class::A::@method::<
    staticType: null
  element: <testLibrary>::@class::A::@method::<
''');
  }

  test_operator_lt_qualified_inherited_onlyLtEq() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  bool operator <=(A other) => true;
}

class B extends A {}

/// [B.<]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: B
      element: <testLibrary>::@class::B
    CommentReferenceComponent
      period: .
      name: <
      element: <null>
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: B
      element: <testLibrary>::@class::B
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: <
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_operator_lt_qualified_onlyLtEq() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  bool operator <=(A other) => true;
}

/// [A.<]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: <
      element: <null>
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: <
      element: <null>
      staticType: null
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_operator_lt_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [<]
class A {
  bool operator <(A other) => true;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: <
      element: <testLibrary>::@class::A::@method::<
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: <
    element: <testLibrary>::@class::A::@method::<
    staticType: null
  element: <testLibrary>::@class::A::@method::<
''');
  }

  test_operator_lt_unqualified_onlyLtEq() async {
    var result = await resolveTestCodeWithDiagnostics('''
/// [<]
class A {
  bool operator <=(A other) => true;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: <
      element: <null>
  expression: SimpleIdentifier
    token: <
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_operator_qualified_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', '''
class A {
  A operator +(A other) => this;
}
''');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as p;

/// [p.A.operator +]
void f() {}
''');
    var node = result.findNode.commentReference('p.A.operator +]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: package:test/a.dart::@class::A
    CommentReferenceComponent
      period: .
      operatorKeyword: operator
      name: +
      element: package:test/a.dart::@class::A::@method::+
      lookupInterface: package:test/a.dart::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: package:test/a.dart::@class::A
        staticType: null
      element: package:test/a.dart::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: +
      element: package:test/a.dart::@class::A::@method::+
      staticType: null
    staticType: null
  element: package:test/a.dart::@class::A::@method::+
''');
  }

  test_operator_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics('''
class A {
  /// [operator +] and [+]
  A operator +(A other) => this;
}
''');
    var node = result.findNode.commentReference('operator +]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      operatorKeyword: operator
      name: +
      element: <testLibrary>::@class::A::@method::+
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: +
    element: <testLibrary>::@class::A::@method::+
    staticType: null
  element: <testLibrary>::@class::A::@method::+
''');
    var bare = result.findNode.commentReference('+]\n');
    assertResolvedNodeText(bare, r'''
CommentReference
  components
    CommentReferenceComponent
      name: +
      element: <testLibrary>::@class::A::@method::+
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: +
    element: <testLibrary>::@class::A::@method::+
    staticType: null
  element: <testLibrary>::@class::A::@method::+
''');
  }

  test_parentheses_arguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

/// [foo(a, b)]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@function::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: null
  parentheses
    left: ( @23
    right: ) @28
  element: <testLibrary>::@function::foo
''');
  }

  test_parentheses_blockComment() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/** [foo()] */
void foo() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@function::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: null
  parentheses
    left: ( @8
    right: ) @9
  element: <testLibrary>::@function::foo
''');
  }

  test_parentheses_blockComment_secondLine() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/**
 * Text.
 * [foo()]
 */
void foo() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@function::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: null
  parentheses
    left: ( @20
    right: ) @21
  element: <testLibrary>::@function::foo
''');
  }

  test_parentheses_class() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

/// [A()]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  parentheses
    left: ( @18
    right: ) @19
  element: <testLibrary>::@class::A
''');
  }

  test_parentheses_class_constructor_named_qualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A.named();
}

/// [A.named()]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: named
      element: <testLibrary>::@class::A::@constructor::named
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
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
  parentheses
    left: ( @38
    right: ) @39
  element: <testLibrary>::@class::A::@constructor::named
''');
  }

  test_parentheses_class_constructor_unnamed_qualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  A();
}

/// [A.new()]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: new
      element: <testLibrary>::@class::A::@constructor::new
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: new
      element: <testLibrary>::@class::A::@constructor::new
      staticType: null
    element: <testLibrary>::@class::A::@constructor::new
    staticType: null
  parentheses
    left: ( @30
    right: ) @31
  element: <testLibrary>::@class::A::@constructor::new
''');
  }

  test_parentheses_class_instanceMethod_qualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo() {}
}

/// [A.foo()]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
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
  parentheses
    left: ( @39
    right: ) @40
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_parentheses_class_instanceMethod_qualified_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'test.dart' as p;

class A {
  void foo() {}
}

/// [p.A.foo()]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: <testLibrary>::@class::A
        staticType: null
      element: <testLibrary>::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: <testLibrary>::@class::A::@method::foo
      staticType: null
    staticType: null
  parentheses
    left: ( @67
    right: ) @68
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_parentheses_class_instanceMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  /// [foo()]
  void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: null
  parentheses
    left: ( @20
    right: ) @21
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_parentheses_enum_instanceMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E {
  /// [foo()]
  v;

  void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@enum::E::@method::foo
      lookupInterface: <testLibrary>::@enum::E
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@enum::E::@method::foo
    staticType: null
  parentheses
    left: ( @19
    right: ) @20
  element: <testLibrary>::@enum::E::@method::foo
''');
  }

  test_parentheses_extension_instanceMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension E on int {
  /// [foo()]
  void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extension::E::@method::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extension::E::@method::foo
    staticType: null
  parentheses
    left: ( @31
    right: ) @32
  element: <testLibrary>::@extension::E::@method::foo
''');
  }

  test_parentheses_extensionType_instanceMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type E(int it) {
  /// [foo()]
  void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@extensionType::E::@method::foo
      lookupInterface: <testLibrary>::@extensionType::E
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@extensionType::E::@method::foo
    staticType: null
  parentheses
    left: ( @37
    right: ) @38
  element: <testLibrary>::@extensionType::E::@method::foo
''');
  }

  test_parentheses_formalParameters() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [foo(int a)]
void foo(int a) {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@function::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: null
  parentheses
    left: ( @8
    right: ) @14
  element: <testLibrary>::@function::foo
''');
  }

  test_parentheses_inPart() async {
    var part = getFile('$testPackageLibPath/part.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
part 'part.dart';
''',
      part: r'''
part of 'test.dart';

/// [foo()]
void foo() {}
''',
    });

    var node = results[part]!.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@function::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: null
  parentheses
    left: ( @30
    right: ) @31
  element: <testLibrary>::@function::foo
''');
  }

  test_parentheses_invalid_ambiguous() async {
    newFile('$testPackageLibPath/a1.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/a2.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a1.dart';
//     ^^^^^^^^^
// [diag.unusedImport] Unused import: 'a1.dart'.
import 'a2.dart';
//     ^^^^^^^^^
// [diag.unusedImport] Unused import: 'a2.dart'.

/// [A()]
//   ^
// [diag.ambiguousCommentReferenceName] The name 'A' is ambiguous because it is defined in the libraries 'package:test/a1.dart' and 'package:test/a2.dart'.
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: multiplyDefinedElement
        package:test/a1.dart::@class::A
        package:test/a2.dart::@class::A
  expression: SimpleIdentifier
    token: A
    element: multiplyDefinedElement
      package:test/a1.dart::@class::A
      package:test/a2.dart::@class::A
    staticType: null
  parentheses
    left: ( @43
    right: ) @44
  element: multiplyDefinedElement
    package:test/a1.dart::@class::A
    package:test/a2.dart::@class::A
''');
  }

  test_parentheses_invalid_unresolved() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [foo()]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <null>
  expression: SimpleIdentifier
    token: foo
    element: <null>
    staticType: null
  parentheses
    left: ( @8
    right: ) @9
  element: <null>
''');
  }

  test_parentheses_mixin_instanceMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
mixin M {
  /// [foo()]
  void foo() {}
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@mixin::M::@method::foo
      lookupInterface: <testLibrary>::@mixin::M
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@mixin::M::@method::foo
    staticType: null
  parentheses
    left: ( @20
    right: ) @21
  element: <testLibrary>::@mixin::M::@method::foo
''');
  }

  test_parentheses_nested() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [foo(bar())]
void foo() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@function::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: null
  parentheses
    left: ( @8
    right: ) @14
  element: <testLibrary>::@function::foo
''');
  }

  test_parentheses_notReference_bracketInside() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

/// [foo(a, [b])]
void f() {}
''');

    var node = result.findNode.singleComment;
    assertResolvedNodeText(node, r'''
Comment
  tokens
    /// [foo(a, [b])]
''');
  }

  test_parentheses_notReference_inlineLink() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

/// [foo()](https://dart.dev)
void f() {}
''');

    var node = result.findNode.singleComment;
    assertResolvedNodeText(node, r'''
Comment
  tokens
    /// [foo()](https://dart.dev)
''');
  }

  test_parentheses_notReference_linkReferenceDefinition() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

/// [foo()]: https://dart.dev
void f() {}
''');

    var node = result.findNode.singleComment;
    assertResolvedNodeText(node, r'''
Comment
  tokens
    /// [foo()]: https://dart.dev
''');
  }

  test_parentheses_notReference_listLiteral() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

/// [foo(), bar()]
void f() {}
''');

    var node = result.findNode.singleComment;
    assertResolvedNodeText(node, r'''
Comment
  tokens
    /// [foo(), bar()]
''');
  }

  test_parentheses_notReference_noName() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

/// [(a)]
void f() {}
''');

    var node = result.findNode.singleComment;
    assertResolvedNodeText(node, r'''
Comment
  tokens
    /// [(a)]
''');
  }

  test_parentheses_notReference_noName_afterPeriod() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

/// [a.(x)]
void f() {}
''');

    var node = result.findNode.singleComment;
    assertResolvedNodeText(node, r'''
Comment
  tokens
    /// [a.(x)]
''');
  }

  test_parentheses_notReference_noName_space() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

/// [ (a)]
void f() {}
''');

    var node = result.findNode.singleComment;
    assertResolvedNodeText(node, r'''
Comment
  tokens
    /// [ (a)]
''');
  }

  test_parentheses_notReference_notName() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

/// [1()]
void f() {}
''');

    var node = result.findNode.singleComment;
    assertResolvedNodeText(node, r'''
Comment
  tokens
    /// [1()]
''');
  }

  test_parentheses_notReference_notScanned() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

/// [foo(don't)]
void f() {}
''');

    var node = result.findNode.singleComment;
    assertResolvedNodeText(node, r'''
Comment
  tokens
    /// [foo(don't)]
''');
  }

  test_parentheses_notReference_question() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

/// [foo?()]
void f() {}
''');

    var node = result.findNode.singleComment;
    assertResolvedNodeText(node, r'''
Comment
  tokens
    /// [foo?()]
''');
  }

  test_parentheses_notReference_textAfter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

/// [foo()bar]
void f() {}
''');

    var node = result.findNode.singleComment;
    assertResolvedNodeText(node, r'''
Comment
  tokens
    /// [foo()bar]
''');
  }

  test_parentheses_notReference_unbalanced() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

/// [foo(a]
void f() {}
''');

    var node = result.findNode.singleComment;
    assertResolvedNodeText(node, r'''
Comment
  tokens
    /// [foo(a]
''');
  }

  test_parentheses_onLibrary() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [foo()]
library;

void foo() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@function::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: null
  parentheses
    left: ( @8
    right: ) @9
  element: <testLibrary>::@function::foo
''');
  }

  test_parentheses_operator_qualified_withKeyword() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  bool operator ==(Object other) => false;
}

/// [A.operator ==()]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      operatorKeyword: operator
      name: ==
      element: <testLibrary>::@class::A::@method::==
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: ==
      element: <testLibrary>::@class::A::@method::==
      staticType: null
    element: <testLibrary>::@class::A::@method::==
    staticType: null
  parentheses
    left: ( @74
    right: ) @75
  element: <testLibrary>::@class::A::@method::==
''');
  }

  test_parentheses_operator_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  /// [^()]
  int operator ^(int other) => 0;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: ^
      element: <testLibrary>::@class::A::@method::^
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: ^
    element: <testLibrary>::@class::A::@method::^
    staticType: null
  parentheses
    left: ( @18
    right: ) @19
  element: <testLibrary>::@class::A::@method::^
''');
  }

  test_parentheses_operator_unqualified_withKeyword() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  /// [operator ==()]
  bool operator ==(Object other) => false;
}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      operatorKeyword: operator
      name: ==
      element: <testLibrary>::@class::A::@method::==
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: ==
    element: <testLibrary>::@class::A::@method::==
    staticType: null
  parentheses
    left: ( @28
    right: ) @29
  element: <testLibrary>::@class::A::@method::==
''');
  }

  test_parentheses_quotedParenthesis() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [foo(')')]
void foo() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@function::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: null
  parentheses
    left: ( @8
    right: ) @12
  element: <testLibrary>::@function::foo
''');
  }

  test_parentheses_secondLine() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// Text.
/// [foo()]
void foo() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@function::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: null
  parentheses
    left: ( @18
    right: ) @19
  element: <testLibrary>::@function::foo
''');
  }

  test_parentheses_spaceAfter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [foo() ]
void foo() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@function::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: null
  parentheses
    left: ( @8
    right: ) @9
  element: <testLibrary>::@function::foo
''');
  }

  test_parentheses_spaceBefore() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [foo ()]
void foo() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@function::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: null
  parentheses
    left: ( @9
    right: ) @10
  element: <testLibrary>::@function::foo
''');
  }

  test_parentheses_topLevelFunction() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

/// [foo()]
void f() {}
''');

    var node = result.findNode.singleCommentReference;
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@function::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: null
  parentheses
    left: ( @23
    right: ) @24
  element: <testLibrary>::@function::foo
''');
  }

  test_parentheses_typeArguments() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [List<int>.filled(3, 0)]
void f() {}
''');

    var node = result.findNode.commentReference('List<int>');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: List
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: int
                element: dart:core::@class::int
            expression: SimpleIdentifier
              token: int
              element: dart:core::@class::int
              staticType: null
            element: dart:core::@class::int
        rightBracket: >
      element: dart:core::@class::List
    CommentReferenceComponent
      period: .
      name: filled
      element: dart:core::@class::List::@constructor::filled
      lookupInterface: dart:core::@class::List
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: List
      element: dart:core::@class::List
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: filled
      element: dart:core::@class::List::@constructor::filled
      staticType: null
    element: dart:core::@class::List::@constructor::filled
    staticType: null
  parentheses
    left: ( @21
    right: ) @26
  element: dart:core::@class::List::@constructor::filled
''');
  }

  test_parentheses_typeArguments_last() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo<T>() {}

/// [foo<int>()]
void f() {}
''');

    var node = result.findNode.commentReference('foo<int>');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: int
                element: dart:core::@class::int
            expression: SimpleIdentifier
              token: int
              element: dart:core::@class::int
              staticType: null
            element: dart:core::@class::int
        rightBracket: >
      element: <testLibrary>::@function::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: null
  parentheses
    left: ( @31
    right: ) @32
  element: <testLibrary>::@function::foo
''');
  }

  test_parentheses_unterminated() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

/// [foo(
void f() {}
''');

    var node = result.findNode.singleComment;
    assertResolvedNodeText(node, r'''
Comment
  references
    CommentReference
      components
        CommentReferenceComponent
          name: foo
          element: <testLibrary>::@function::foo
      expression: SimpleIdentifier
        token: foo
        element: <testLibrary>::@function::foo
        staticType: null
      element: <testLibrary>::@function::foo
  tokens
    /// [foo(
''');
  }

  test_partialResolution_qualified_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', 'class A {}');
    var result = await resolveTestCodeWithDiagnostics('''
import 'a.dart' as p;

/// [p.A.missing]
void f() {}
''');
    var node = result.findNode.commentReference('p.A.missing]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: package:test/a.dart::@class::A
    CommentReferenceComponent
      period: .
      name: missing
      element: <null>
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: package:test/a.dart::@class::A
        staticType: null
      element: package:test/a.dart::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: missing
      element: <null>
      staticType: null
    staticType: null
  element: <null>
''');
  }

  test_partOf_importPrefix_unqualified_deferred() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
class B {}
''');
    var part = getFile('$testPackageLibPath/part.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
import 'a.dart' as p;

part 'part.dart';

/// [p]
void f(p.A a) {}
''',
      part: r'''
part of 'test.dart';

import 'b.dart' deferred as p;

/// [p]
void g() {}
''',
    });

    nodeTextConfiguration.withImportPrefixScopeLibraries = true;

    var libraryNode = results[testFile]!.findNode.singleCommentReference;
    assertResolvedNodeText(libraryNode, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
        scopeLibraries
          package:test/a.dart
  expression: SimpleIdentifier
    token: p
    element: <testLibraryFragment>::@prefix::p
      scopeLibraries
        package:test/a.dart
    staticType: null
  element: <testLibraryFragment>::@prefix::p
    scopeLibraries
      package:test/a.dart
''');

    var partNode = results[part]!.findNode.singleCommentReference;
    assertResolvedNodeText(partNode, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@fragment::package:test/part.dart::@prefix::p
        scopeLibraries
          package:test/b.dart
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@fragment::package:test/part.dart::@prefix::p
      scopeLibraries
        package:test/b.dart
    staticType: null
  element: <testLibrary>::@fragment::package:test/part.dart::@prefix::p
    scopeLibraries
      package:test/b.dart
''');
  }

  test_partOf_importPrefix_unqualified_extendsLibraryImportPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
class B {}
''');
    var part = getFile('$testPackageLibPath/part.dart');
    var results = await resolveFilesWithDiagnostics({
      testFile: r'''
import 'a.dart' as p;

part 'part.dart';

/// [p]
void f(p.A a) {}
''',
      part: r'''
part of 'test.dart';

import 'b.dart' as p;

/// [p]
//   ^
// [diag.ambiguousCommentReferencePrefix] The prefix 'p' can't be used to reference a library, because it's used to import more than one library: 'package:test/a.dart' and 'package:test/b.dart'.
void g(p.B b) {}
''',
    });

    nodeTextConfiguration.withImportPrefixScopeLibraries = true;

    var libraryNode = results[testFile]!.findNode.singleCommentReference;
    assertResolvedNodeText(libraryNode, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
        scopeLibraries
          package:test/a.dart
  expression: SimpleIdentifier
    token: p
    element: <testLibraryFragment>::@prefix::p
      scopeLibraries
        package:test/a.dart
    staticType: null
  element: <testLibraryFragment>::@prefix::p
    scopeLibraries
      package:test/a.dart
''');

    var partNode = results[part]!.findNode.singleCommentReference;
    assertResolvedNodeText(partNode, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibrary>::@fragment::package:test/part.dart::@prefix::p
        scopeLibraries
          package:test/b.dart
          package:test/a.dart
  expression: SimpleIdentifier
    token: p
    element: <testLibrary>::@fragment::package:test/part.dart::@prefix::p
      scopeLibraries
        package:test/b.dart
        package:test/a.dart
    staticType: null
  element: <testLibrary>::@fragment::package:test/part.dart::@prefix::p
    scopeLibraries
      package:test/b.dart
      package:test/a.dart
''');
  }

  test_question_class() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {}

/// [A?]
void f() {}
''');

    var node = result.findNode.commentReference('A?]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
  question: ?
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_question_class_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

/// [p.A?]
void f() {}
''');

    var node = result.findNode.commentReference('p.A?]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: package:test/a.dart::@class::A
  question: ?
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: p
      element: <testLibraryFragment>::@prefix::p
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: A
      element: package:test/a.dart::@class::A
      staticType: null
    element: package:test/a.dart::@class::A
    staticType: null
  element: package:test/a.dart::@class::A
''');
  }

  test_question_invalid_unresolved() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [A?]
void f() {}
''');

    var node = result.findNode.commentReference('A?]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <null>
  question: ?
  expression: SimpleIdentifier
    token: A
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_question_topLevelFunction() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo() {}

/// [foo?]
void f() {}
''');

    var node = result.findNode.commentReference('foo?]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      element: <testLibrary>::@function::foo
  question: ?
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: null
  element: <testLibrary>::@function::foo
''');
  }

  test_setter_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  /// [x] in A
  mA() {}
  set x(value) {}
}

class B extends A {
  /// [x] in B
  mB() {}
}
''');

    var node1 = result.findNode.commentReference('x] in A');
    assertResolvedNodeText(node1, r'''
CommentReference
  components
    CommentReferenceComponent
      name: x
      element: <testLibrary>::@class::A::@setter::x
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: x
    element: <testLibrary>::@class::A::@setter::x
    staticType: null
  element: <testLibrary>::@class::A::@setter::x
''');

    var node2 = result.findNode.commentReference('x] in B');
    assertResolvedNodeText(node2, r'''
CommentReference
  components
    CommentReferenceComponent
      name: x
      element: <testLibrary>::@class::A::@setter::x
      lookupInterface: <testLibrary>::@class::B
  expression: SimpleIdentifier
    token: x
    element: <testLibrary>::@class::A::@setter::x
    staticType: null
  element: <testLibrary>::@class::A::@setter::x
''');
  }

  test_typeArguments_argument_class_importPrefix() async {
    newFile('$testPackageLibPath/b.dart', r'''
class B {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'b.dart' as p;

class A<T> {}

/// [A<p.B>]
void f() {}
''');

    var node = result.findNode.commentReference('A<p.B>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: p
                element: <testLibraryFragment>::@prefix::p
              CommentReferenceComponent
                period: .
                name: B
                element: package:test/b.dart::@class::B
            expression: PrefixedIdentifier
              prefix: SimpleIdentifier
                token: p
                element: <testLibraryFragment>::@prefix::p
                staticType: null
              period: .
              identifier: SimpleIdentifier
                token: B
                element: package:test/b.dart::@class::B
                staticType: null
              element: package:test/b.dart::@class::B
              staticType: null
            element: package:test/b.dart::@class::B
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_argument_class_instanceGetter_qualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {}
class B {
  int get foo => 0;
}

/// [A<B.foo>]
void f() {}
''');

    var node = result.findNode.commentReference('A<B.foo>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
              CommentReferenceComponent
                period: .
                name: foo
                element: <testLibrary>::@class::B::@getter::foo
                lookupInterface: <testLibrary>::@class::B
            expression: PrefixedIdentifier
              prefix: SimpleIdentifier
                token: B
                element: <testLibrary>::@class::B
                staticType: null
              period: .
              identifier: SimpleIdentifier
                token: foo
                element: <testLibrary>::@class::B::@getter::foo
                staticType: null
              element: <testLibrary>::@class::B::@getter::foo
              staticType: null
            element: <testLibrary>::@class::B::@getter::foo
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_argument_class_question() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {}
class B {}

/// [A<B?>]
void f() {}
''');

    var node = result.findNode.commentReference('A<B?>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            question: ?
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_argument_dynamic() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {}

/// [A<dynamic>]
void f() {}
''');

    var node = result.findNode.commentReference('A<dynamic>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: dynamic
                element: dynamic
            expression: SimpleIdentifier
              token: dynamic
              element: dynamic
              staticType: null
            element: dynamic
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_argument_enum() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {}
enum E { v }

/// [A<E>]
void f() {}
''');

    var node = result.findNode.commentReference('A<E>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: E
                element: <testLibrary>::@enum::E
            expression: SimpleIdentifier
              token: E
              element: <testLibrary>::@enum::E
              staticType: null
            element: <testLibrary>::@enum::E
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_argument_extension() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {}
extension E on int {}

/// [A<E>]
void f() {}
''');

    var node = result.findNode.commentReference('A<E>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: E
                element: <testLibrary>::@extension::E
            expression: SimpleIdentifier
              token: E
              element: <testLibrary>::@extension::E
              staticType: null
            element: <testLibrary>::@extension::E
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_argument_extensionType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {}
extension type B(int it) {}

/// [A<B>]
void f() {}
''');

    var node = result.findNode.commentReference('A<B>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@extensionType::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@extensionType::B
              staticType: null
            element: <testLibrary>::@extensionType::B
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_argument_importPrefix() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'dart:math' as p;

class A<T> {}

/// [A<p>]
void f() {}
''');

    var node = result.findNode.commentReference('A<p>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: p
                element: <testLibraryFragment>::@prefix::p
            expression: SimpleIdentifier
              token: p
              element: <testLibraryFragment>::@prefix::p
              staticType: null
            element: <testLibraryFragment>::@prefix::p
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_argument_importPrefix_invalid_ambiguous() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/b.dart', r'''
class B {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;
import 'b.dart' as p;

class C<T> {}

/// [C<p>]
//     ^
// [diag.ambiguousCommentReferencePrefix] The prefix 'p' can't be used to reference a library, because it's used to import more than one library: 'package:test/a.dart' and 'package:test/b.dart'.
void f(p.A a, p.B b) {}
''');

    var node = result.findNode.commentReference('C<p>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: C
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: p
                element: <testLibraryFragment>::@prefix::p
            expression: SimpleIdentifier
              token: p
              element: <testLibraryFragment>::@prefix::p
              staticType: null
            element: <testLibraryFragment>::@prefix::p
        rightBracket: >
      element: <testLibrary>::@class::C
  expression: SimpleIdentifier
    token: C
    element: <testLibrary>::@class::C
    staticType: null
  element: <testLibrary>::@class::C
''');
  }

  test_typeArguments_argument_invalid_ambiguous() async {
    newFile('$testPackageLibPath/a1.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/a2.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a1.dart';
//     ^^^^^^^^^
// [diag.unusedImport] Unused import: 'a1.dart'.
import 'a2.dart';
//     ^^^^^^^^^
// [diag.unusedImport] Unused import: 'a2.dart'.

class C<T> {}

/// [C<A>]
//     ^
// [diag.ambiguousCommentReferenceName] The name 'A' is ambiguous because it is defined in the libraries 'package:test/a1.dart' and 'package:test/a2.dart'.
void f() {}
''');

    var node = result.findNode.commentReference('C<A>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: C
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: A
                element: multiplyDefinedElement
                  package:test/a1.dart::@class::A
                  package:test/a2.dart::@class::A
            expression: SimpleIdentifier
              token: A
              element: multiplyDefinedElement
                package:test/a1.dart::@class::A
                package:test/a2.dart::@class::A
              staticType: null
            element: multiplyDefinedElement
              package:test/a1.dart::@class::A
              package:test/a2.dart::@class::A
        rightBracket: >
      element: <testLibrary>::@class::C
  expression: SimpleIdentifier
    token: C
    element: <testLibrary>::@class::C
    staticType: null
  element: <testLibrary>::@class::C
''');
  }

  test_typeArguments_argument_invalid_unresolved() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {}

/// [A<B>]
void f() {}
''');

    var node = result.findNode.commentReference('A<B>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <null>
            expression: SimpleIdentifier
              token: B
              element: <null>
              staticType: null
            element: <null>
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_argument_mixin() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {}
mixin M {}

/// [A<M>]
void f() {}
''');

    var node = result.findNode.commentReference('A<M>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: M
                element: <testLibrary>::@mixin::M
            expression: SimpleIdentifier
              token: M
              element: <testLibrary>::@mixin::M
              staticType: null
            element: <testLibrary>::@mixin::M
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_argument_never() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {}

/// [A<Never>]
void f() {}
''');

    var node = result.findNode.commentReference('A<Never>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: Never
                element: Never
            expression: SimpleIdentifier
              token: Never
              element: Never
              staticType: null
            element: Never
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_argument_topLevelFunction() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {}
void foo() {}

/// [A<foo>]
void f() {}
''');

    var node = result.findNode.commentReference('A<foo>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: foo
                element: <testLibrary>::@function::foo
            expression: SimpleIdentifier
              token: foo
              element: <testLibrary>::@function::foo
              staticType: null
            element: <testLibrary>::@function::foo
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_argument_typeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {}
typedef B = int;

/// [A<B>]
void f() {}
''');

    var node = result.findNode.commentReference('A<B>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@typeAlias::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@typeAlias::B
              staticType: null
            element: <testLibrary>::@typeAlias::B
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_argument_typeParameter() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
/// [A<T>]
class A<T> {}
''');

    var node = result.findNode.commentReference('A<T>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: T
                element: #E0 T
            expression: SimpleIdentifier
              token: T
              element: #E0 T
              staticType: null
            element: #E0 T
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_argument_typeParameter_invalid_notInScope() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {}

/// [A<T>]
void f() {}
''');

    var node = result.findNode.commentReference('A<T>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: T
                element: <null>
            expression: SimpleIdentifier
              token: T
              element: <null>
              staticType: null
            element: <null>
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_argument_typeParameter_ofMethod() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  /// [A<U>]
  void foo<U>() {}
}
''');

    var node = result.findNode.commentReference('A<U>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: U
                element: #E0 U
            expression: SimpleIdentifier
              token: U
              element: #E0 U
              staticType: null
            element: #E0 U
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_argument_void() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {}

/// [A<void>]
void f() {}
''');

    var node = result.findNode.commentReference('A<void>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: void
                element: <null>
            expression: SimpleIdentifier
              token: void
              element: <null>
              staticType: null
            element: <null>
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_class() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {}
class B {}

/// [A<B>]
void f() {}
''');

    var node = result.findNode.commentReference('A<B>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_class_constructor_named_qualified_onClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A.named();
}
class B {}

/// [A<B>.named]
void f() {}
''');

    var node = result.findNode.commentReference('A<B>.named]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: named
      element: <testLibrary>::@class::A::@constructor::named
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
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
  element: <testLibrary>::@class::A::@constructor::named
''');
  }

  test_typeArguments_class_constructor_unnamed_qualified_onClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  A();
}
class B {}

/// [A<B>.new]
void f() {}
''');

    var node = result.findNode.commentReference('A<B>.new]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: new
      element: <testLibrary>::@class::A::@constructor::new
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: A
      element: <testLibrary>::@class::A
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: new
      element: <testLibrary>::@class::A::@constructor::new
      staticType: null
    element: <testLibrary>::@class::A::@constructor::new
    staticType: null
  element: <testLibrary>::@class::A::@constructor::new
''');
  }

  test_typeArguments_class_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T> {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

class B {}

/// [p.A<B>]
void f() {}
''');

    var node = result.findNode.commentReference('p.A<B>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: package:test/a.dart::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: p
      element: <testLibraryFragment>::@prefix::p
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: A
      element: package:test/a.dart::@class::A
      staticType: null
    element: package:test/a.dart::@class::A
    staticType: null
  element: package:test/a.dart::@class::A
''');
  }

  test_typeArguments_class_instanceMethod_qualified_onClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  void foo() {}
}
class B {}

/// [A<B>.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A<B>.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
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
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_typeArguments_class_instanceMethod_qualified_onClassAndMethod() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  void foo<U>() {}
}
class B {}

/// [A<B>.foo<B>]
void f() {}
''');

    var node = result.findNode.commentReference('A<B>.foo<B>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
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
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_typeArguments_class_instanceMethod_qualified_onMethod() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo<T>() {}
}
class B {}

/// [A.foo<B>]
void f() {}
''');

    var node = result.findNode.commentReference('A.foo<B>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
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
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_typeArguments_class_instanceMethod_unqualified() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  void foo<T>() {}

  /// [foo<B>]
  void bar() {}
}
class B {}
''');

    var node = result.findNode.commentReference('foo<B>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@class::A::@method::foo
    staticType: null
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_typeArguments_class_multiple() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T, U> {}
class B {}
class C {}

/// [A<B, C>]
void f() {}
''');

    var node = result.findNode.commentReference('A<B, C>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
          CommentReference
            components
              CommentReferenceComponent
                name: C
                element: <testLibrary>::@class::C
            expression: SimpleIdentifier
              token: C
              element: <testLibrary>::@class::C
              staticType: null
            element: <testLibrary>::@class::C
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_class_nested() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {}
class B<T> {}
class C {}

/// [A<B<C>>]
void f() {}
''');

    var node = result.findNode.commentReference('A<B<C>>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                typeArguments: CommentReferenceTypeArgumentList
                  leftBracket: <
                  arguments
                    CommentReference
                      components
                        CommentReferenceComponent
                          name: C
                          element: <testLibrary>::@class::C
                      expression: SimpleIdentifier
                        token: C
                        element: <testLibrary>::@class::C
                        staticType: null
                      element: <testLibrary>::@class::C
                  rightBracket: >
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibrary>::@class::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_class_question() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {}
class B {}

/// [A<B>?]
void f() {}
''');

    var node = result.findNode.commentReference('A<B>?]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibrary>::@class::A
  question: ?
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@class::A
    staticType: null
  element: <testLibrary>::@class::A
''');
  }

  test_typeArguments_class_staticMethod_qualified_importPrefix_onEach() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A<T> {
  static void foo<U>() {}
}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

class B {}

/// [p<B>.A<B>.foo<B>]
void f() {}
''');

    var node = result.findNode.commentReference('p<B>.A<B>.foo<B>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: package:test/a.dart::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: package:test/a.dart::@class::A::@method::foo
      lookupInterface: package:test/a.dart::@class::A
  expression: PropertyAccess
    target: PrefixedIdentifier
      prefix: SimpleIdentifier
        token: p
        element: <testLibraryFragment>::@prefix::p
        staticType: null
      period: .
      identifier: SimpleIdentifier
        token: A
        element: package:test/a.dart::@class::A
        staticType: null
      element: package:test/a.dart::@class::A
      staticType: null
    operator: .
    propertyName: SimpleIdentifier
      token: foo
      element: package:test/a.dart::@class::A::@method::foo
      staticType: null
    staticType: null
  element: package:test/a.dart::@class::A::@method::foo
''');
  }

  test_typeArguments_class_staticMethod_qualified_onClass() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A<T> {
  static void foo() {}
}
class B {}

/// [A<B>.foo]
void f() {}
''');

    var node = result.findNode.commentReference('A<B>.foo]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibrary>::@class::A
    CommentReferenceComponent
      period: .
      name: foo
      element: <testLibrary>::@class::A::@method::foo
      lookupInterface: <testLibrary>::@class::A
  expression: PrefixedIdentifier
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
  element: <testLibrary>::@class::A::@method::foo
''');
  }

  test_typeArguments_enum() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
enum E<T> { v }
class B {}

/// [E<B>]
void f() {}
''');

    var node = result.findNode.commentReference('E<B>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: E
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibrary>::@enum::E
  expression: SimpleIdentifier
    token: E
    element: <testLibrary>::@enum::E
    staticType: null
  element: <testLibrary>::@enum::E
''');
  }

  test_typeArguments_extensionType() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
extension type A<T>(T it) {}
class B {}

/// [A<B>]
void f() {}
''');

    var node = result.findNode.commentReference('A<B>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibrary>::@extensionType::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@extensionType::A
    staticType: null
  element: <testLibrary>::@extensionType::A
''');
  }

  test_typeArguments_importPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'a.dart' as p;

class B {}

/// [p<B>.A]
void f() {}
''');

    var node = result.findNode.commentReference('p<B>.A]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibraryFragment>::@prefix::p
    CommentReferenceComponent
      period: .
      name: A
      element: package:test/a.dart::@class::A
  expression: PrefixedIdentifier
    prefix: SimpleIdentifier
      token: p
      element: <testLibraryFragment>::@prefix::p
      staticType: null
    period: .
    identifier: SimpleIdentifier
      token: A
      element: package:test/a.dart::@class::A
      staticType: null
    element: package:test/a.dart::@class::A
    staticType: null
  element: package:test/a.dart::@class::A
''');
  }

  test_typeArguments_importPrefix_unqualified_invalid_ambiguousArgument() async {
    newFile('$testPackageLibPath/a1.dart', r'''
class A {}
''');
    newFile('$testPackageLibPath/a2.dart', r'''
class A {}
''');
    var result = await resolveTestCodeWithDiagnostics(r'''
import 'dart:math' as p;
import 'a1.dart';
//     ^^^^^^^^^
// [diag.unusedImport] Unused import: 'a1.dart'.
import 'a2.dart';
//     ^^^^^^^^^
// [diag.unusedImport] Unused import: 'a2.dart'.

/// [p<A>]
//     ^
// [diag.ambiguousCommentReferenceName] The name 'A' is ambiguous because it is defined in the libraries 'package:test/a1.dart' and 'package:test/a2.dart'.
void f() {}
''');

    var node = result.findNode.commentReference('p<A>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: p
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: A
                element: multiplyDefinedElement
                  package:test/a1.dart::@class::A
                  package:test/a2.dart::@class::A
            expression: SimpleIdentifier
              token: A
              element: multiplyDefinedElement
                package:test/a1.dart::@class::A
                package:test/a2.dart::@class::A
              staticType: null
            element: multiplyDefinedElement
              package:test/a1.dart::@class::A
              package:test/a2.dart::@class::A
        rightBracket: >
      element: <testLibraryFragment>::@prefix::p
  expression: SimpleIdentifier
    token: p
    element: <testLibraryFragment>::@prefix::p
    staticType: null
  element: <testLibraryFragment>::@prefix::p
''');
  }

  test_typeArguments_invalid_unresolved() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class B {}

/// [A<B>]
void f() {}
''');

    var node = result.findNode.commentReference('A<B>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <null>
  expression: SimpleIdentifier
    token: A
    element: <null>
    staticType: null
  element: <null>
''');
  }

  test_typeArguments_mixin() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
mixin M<T> {}
class B {}

/// [M<B>]
void f() {}
''');

    var node = result.findNode.commentReference('M<B>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: M
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibrary>::@mixin::M
  expression: SimpleIdentifier
    token: M
    element: <testLibrary>::@mixin::M
    staticType: null
  element: <testLibrary>::@mixin::M
''');
  }

  test_typeArguments_topLevelFunction() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void foo<T>() {}
class B {}

/// [foo<B>]
void f() {}
''');

    var node = result.findNode.commentReference('foo<B>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: foo
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibrary>::@function::foo
  expression: SimpleIdentifier
    token: foo
    element: <testLibrary>::@function::foo
    staticType: null
  element: <testLibrary>::@function::foo
''');
  }

  test_typeArguments_typeAlias() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
typedef A<T> = List<T>;
class B {}

/// [A<B>]
void f() {}
''');

    var node = result.findNode.commentReference('A<B>]');
    assertResolvedNodeText(node, r'''
CommentReference
  components
    CommentReferenceComponent
      name: A
      typeArguments: CommentReferenceTypeArgumentList
        leftBracket: <
        arguments
          CommentReference
            components
              CommentReferenceComponent
                name: B
                element: <testLibrary>::@class::B
            expression: SimpleIdentifier
              token: B
              element: <testLibrary>::@class::B
              staticType: null
            element: <testLibrary>::@class::B
        rightBracket: >
      element: <testLibrary>::@typeAlias::A
  expression: SimpleIdentifier
    token: A
    element: <testLibrary>::@typeAlias::A
    staticType: null
  element: <testLibrary>::@typeAlias::A
''');
  }
}
