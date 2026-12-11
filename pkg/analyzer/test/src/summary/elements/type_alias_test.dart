// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../dart/resolution/node_text_expectations.dart';
import '../elements_base.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(TypeAliasElementTest_keepLinking);
    defineReflectiveTests(TypeAliasElementTest_fromBytes);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

abstract class TypeAliasElementTest extends ElementsBaseTest {
  test_codeRange_functionTypeAlias() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef Raw();

/// Comment 1.
/// Comment 2.
typedef HasDocComment();

@Object()
typedef HasAnnotation();

@Object()
/// Comment 1.
/// Comment 2.
typedef AnnotationThenComment();

/// Comment 1.
/// Comment 2.
@Object()
typedef CommentThenAnnotation();

/// Comment 1.
@Object()
/// Comment 2.
typedef CommentAroundAnnotation();
''');
    configuration.withCodeRanges = true;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 Raw (nameOffset:24) (firstTokenOffset:16) (offset:24)
          element: <testLibrary>::@typeAlias::Raw
        #F2 HasDocComment (nameOffset:70) (firstTokenOffset:32) (offset:70)
          element: <testLibrary>::@typeAlias::HasDocComment
          documentationComment: /// Comment 1.\n/// Comment 2.
        #F3 HasAnnotation (nameOffset:106) (firstTokenOffset:88) (offset:106)
          element: <testLibrary>::@typeAlias::HasAnnotation
          metadata
            annotation_0: Annotation
              atSign: @ @88
              expression: TypeQualifiedConstructorInvocation
                constructorReference: ConstructorReference2
                  typeReference: ConstructorTypeReference
                    name: Object @89
                    element: dart:core::@class::Object
                    type: Object
                  element: dart:core::@class::Object::@constructor::new
                argumentList: ArgumentList
                  leftParenthesis: ( @95
                  rightParenthesis: ) @96
                staticType: Object
              name: SimpleIdentifier
                token: Object @89
                element: dart:core::@class::Object
                staticType: null
              arguments: ArgumentList
                leftParenthesis: ( @95
                rightParenthesis: ) @96
              element: dart:core::@class::Object::@constructor::new
        #F4 AnnotationThenComment (nameOffset:172) (firstTokenOffset:124) (offset:172)
          element: <testLibrary>::@typeAlias::AnnotationThenComment
          documentationComment: /// Comment 1.\n/// Comment 2.
          metadata
            annotation_1: Annotation
              atSign: @ @124
              expression: TypeQualifiedConstructorInvocation
                constructorReference: ConstructorReference2
                  typeReference: ConstructorTypeReference
                    name: Object @125
                    element: dart:core::@class::Object
                    type: Object
                  element: dart:core::@class::Object::@constructor::new
                argumentList: ArgumentList
                  leftParenthesis: ( @131
                  rightParenthesis: ) @132
                staticType: Object
              name: SimpleIdentifier
                token: Object @125
                element: dart:core::@class::Object
                staticType: null
              arguments: ArgumentList
                leftParenthesis: ( @131
                rightParenthesis: ) @132
              element: dart:core::@class::Object::@constructor::new
        #F5 CommentThenAnnotation (nameOffset:246) (firstTokenOffset:198) (offset:246)
          element: <testLibrary>::@typeAlias::CommentThenAnnotation
          documentationComment: /// Comment 1.\n/// Comment 2.
          metadata
            annotation_2: Annotation
              atSign: @ @228
              expression: TypeQualifiedConstructorInvocation
                constructorReference: ConstructorReference2
                  typeReference: ConstructorTypeReference
                    name: Object @229
                    element: dart:core::@class::Object
                    type: Object
                  element: dart:core::@class::Object::@constructor::new
                argumentList: ArgumentList
                  leftParenthesis: ( @235
                  rightParenthesis: ) @236
                staticType: Object
              name: SimpleIdentifier
                token: Object @229
                element: dart:core::@class::Object
                staticType: null
              arguments: ArgumentList
                leftParenthesis: ( @235
                rightParenthesis: ) @236
              element: dart:core::@class::Object::@constructor::new
        #F6 CommentAroundAnnotation (nameOffset:320) (firstTokenOffset:287) (offset:320)
          element: <testLibrary>::@typeAlias::CommentAroundAnnotation
          documentationComment: /// Comment 2.
          metadata
            annotation_3: Annotation
              atSign: @ @287
              expression: TypeQualifiedConstructorInvocation
                constructorReference: ConstructorReference2
                  typeReference: ConstructorTypeReference
                    name: Object @288
                    element: dart:core::@class::Object
                    type: Object
                  element: dart:core::@class::Object::@constructor::new
                argumentList: ArgumentList
                  leftParenthesis: ( @294
                  rightParenthesis: ) @295
                staticType: Object
              name: SimpleIdentifier
                token: Object @288
                element: dart:core::@class::Object
                staticType: null
              arguments: ArgumentList
                leftParenthesis: ( @294
                rightParenthesis: ) @295
              element: dart:core::@class::Object::@constructor::new
  typeAliases
    isSimplyBounded Raw
      reference: <testLibrary>::@typeAlias::Raw
      firstFragment: #F1
      aliasedType: dynamic Function()
    isSimplyBounded HasDocComment
      reference: <testLibrary>::@typeAlias::HasDocComment
      firstFragment: #F2
      documentationComment: /// Comment 1.\n/// Comment 2.
      aliasedType: dynamic Function()
    isSimplyBounded HasAnnotation
      reference: <testLibrary>::@typeAlias::HasAnnotation
      firstFragment: #F3
      metadata
        annotation_0
      aliasedType: dynamic Function()
    isSimplyBounded AnnotationThenComment
      reference: <testLibrary>::@typeAlias::AnnotationThenComment
      firstFragment: #F4
      documentationComment: /// Comment 1.\n/// Comment 2.
      metadata
        annotation_1
      aliasedType: dynamic Function()
    isSimplyBounded CommentThenAnnotation
      reference: <testLibrary>::@typeAlias::CommentThenAnnotation
      firstFragment: #F5
      documentationComment: /// Comment 1.\n/// Comment 2.
      metadata
        annotation_2
      aliasedType: dynamic Function()
    isSimplyBounded CommentAroundAnnotation
      reference: <testLibrary>::@typeAlias::CommentAroundAnnotation
      firstFragment: #F6
      documentationComment: /// Comment 2.
      metadata
        annotation_3
      aliasedType: dynamic Function()
''');
  }

  test_codeRange_genericTypeAlias() async {
    var library = await buildLibrary(r'''
typedef Raw = Function();

/// Comment 1.
/// Comment 2.
typedef HasDocComment = Function();

@Object()
typedef HasAnnotation = Function();

@Object()
/// Comment 1.
/// Comment 2.
typedef AnnotationThenComment = Function();

/// Comment 1.
/// Comment 2.
@Object()
typedef CommentThenAnnotation = Function();

/// Comment 1.
@Object()
/// Comment 2.
typedef CommentAroundAnnotation = Function();
''');
    configuration.withCodeRanges = true;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 Raw (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::Raw
        #F2 HasDocComment (nameOffset:65) (firstTokenOffset:27) (offset:65)
          element: <testLibrary>::@typeAlias::HasDocComment
          documentationComment: /// Comment 1.\n/// Comment 2.
        #F3 HasAnnotation (nameOffset:112) (firstTokenOffset:94) (offset:112)
          element: <testLibrary>::@typeAlias::HasAnnotation
          metadata
            annotation_0: Annotation
              atSign: @ @94
              expression: TypeQualifiedConstructorInvocation
                constructorReference: ConstructorReference2
                  typeReference: ConstructorTypeReference
                    name: Object @95
                    element: dart:core::@class::Object
                    type: Object
                  element: dart:core::@class::Object::@constructor::new
                argumentList: ArgumentList
                  leftParenthesis: ( @101
                  rightParenthesis: ) @102
                staticType: Object
              name: SimpleIdentifier
                token: Object @95
                element: dart:core::@class::Object
                staticType: null
              arguments: ArgumentList
                leftParenthesis: ( @101
                rightParenthesis: ) @102
              element: dart:core::@class::Object::@constructor::new
        #F4 AnnotationThenComment (nameOffset:189) (firstTokenOffset:141) (offset:189)
          element: <testLibrary>::@typeAlias::AnnotationThenComment
          documentationComment: /// Comment 1.\n/// Comment 2.
          metadata
            annotation_1: Annotation
              atSign: @ @141
              expression: TypeQualifiedConstructorInvocation
                constructorReference: ConstructorReference2
                  typeReference: ConstructorTypeReference
                    name: Object @142
                    element: dart:core::@class::Object
                    type: Object
                  element: dart:core::@class::Object::@constructor::new
                argumentList: ArgumentList
                  leftParenthesis: ( @148
                  rightParenthesis: ) @149
                staticType: Object
              name: SimpleIdentifier
                token: Object @142
                element: dart:core::@class::Object
                staticType: null
              arguments: ArgumentList
                leftParenthesis: ( @148
                rightParenthesis: ) @149
              element: dart:core::@class::Object::@constructor::new
        #F5 CommentThenAnnotation (nameOffset:274) (firstTokenOffset:226) (offset:274)
          element: <testLibrary>::@typeAlias::CommentThenAnnotation
          documentationComment: /// Comment 1.\n/// Comment 2.
          metadata
            annotation_2: Annotation
              atSign: @ @256
              expression: TypeQualifiedConstructorInvocation
                constructorReference: ConstructorReference2
                  typeReference: ConstructorTypeReference
                    name: Object @257
                    element: dart:core::@class::Object
                    type: Object
                  element: dart:core::@class::Object::@constructor::new
                argumentList: ArgumentList
                  leftParenthesis: ( @263
                  rightParenthesis: ) @264
                staticType: Object
              name: SimpleIdentifier
                token: Object @257
                element: dart:core::@class::Object
                staticType: null
              arguments: ArgumentList
                leftParenthesis: ( @263
                rightParenthesis: ) @264
              element: dart:core::@class::Object::@constructor::new
        #F6 CommentAroundAnnotation (nameOffset:359) (firstTokenOffset:326) (offset:359)
          element: <testLibrary>::@typeAlias::CommentAroundAnnotation
          documentationComment: /// Comment 2.
          metadata
            annotation_3: Annotation
              atSign: @ @326
              expression: TypeQualifiedConstructorInvocation
                constructorReference: ConstructorReference2
                  typeReference: ConstructorTypeReference
                    name: Object @327
                    element: dart:core::@class::Object
                    type: Object
                  element: dart:core::@class::Object::@constructor::new
                argumentList: ArgumentList
                  leftParenthesis: ( @333
                  rightParenthesis: ) @334
                staticType: Object
              name: SimpleIdentifier
                token: Object @327
                element: dart:core::@class::Object
                staticType: null
              arguments: ArgumentList
                leftParenthesis: ( @333
                rightParenthesis: ) @334
              element: dart:core::@class::Object::@constructor::new
  typeAliases
    isSimplyBounded Raw
      reference: <testLibrary>::@typeAlias::Raw
      firstFragment: #F1
      aliasedType: dynamic Function()
    isSimplyBounded HasDocComment
      reference: <testLibrary>::@typeAlias::HasDocComment
      firstFragment: #F2
      documentationComment: /// Comment 1.\n/// Comment 2.
      aliasedType: dynamic Function()
    isSimplyBounded HasAnnotation
      reference: <testLibrary>::@typeAlias::HasAnnotation
      firstFragment: #F3
      metadata
        annotation_0
      aliasedType: dynamic Function()
    isSimplyBounded AnnotationThenComment
      reference: <testLibrary>::@typeAlias::AnnotationThenComment
      firstFragment: #F4
      documentationComment: /// Comment 1.\n/// Comment 2.
      metadata
        annotation_1
      aliasedType: dynamic Function()
    isSimplyBounded CommentThenAnnotation
      reference: <testLibrary>::@typeAlias::CommentThenAnnotation
      firstFragment: #F5
      documentationComment: /// Comment 1.\n/// Comment 2.
      metadata
        annotation_2
      aliasedType: dynamic Function()
    isSimplyBounded CommentAroundAnnotation
      reference: <testLibrary>::@typeAlias::CommentAroundAnnotation
      firstFragment: #F6
      documentationComment: /// Comment 2.
      metadata
        annotation_3
      aliasedType: dynamic Function()
''');
  }

  test_functionTypeAlias_enclosingElements() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef void F<T>(int a);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:29) (firstTokenOffset:16) (offset:29)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:31) (firstTokenOffset:31) (offset:31)
              element: #E0 T
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: unrelated
      aliasedType: void Function(int)
''');
  }

  test_functionTypeAlias_type_element() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef T F<T>();
void f(F<int> a) {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:26) (firstTokenOffset:16) (offset:26)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:28) (firstTokenOffset:28) (offset:28)
              element: #E0 T
      functions
        #F3 isComplete isOriginDeclaration isStatic f (nameOffset:39) (firstTokenOffset:34) (offset:39)
          element: <testLibrary>::@function::f
          formalParameters
            #F4 requiredPositional isOriginDeclaration a (nameOffset:48) (firstTokenOffset:41) (offset:48)
              element: <testLibrary>::@function::f::@formalParameter::a
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: covariant
      aliasedType: T Function()
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F3
      formalParameters
        #E1 requiredPositional a
          firstFragment: #F4
          type: int Function()
            alias: <testLibrary>::@typeAlias::F
              typeArguments
                int
      returnType: void
''');
  }

  test_functionTypeAlias_typeParameters_variance_beforeClass() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef void F<T>(C<T> x);
class C<in T> {}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:49) (firstTokenOffset:43) (offset:49)
          element: <testLibrary>::@class::C
          typeParameters
            #F2 T (nameOffset:54) (firstTokenOffset:51) (offset:54)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:49)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
      typeAliases
        #F4 F (nameOffset:29) (firstTokenOffset:16) (offset:29)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F5 T (nameOffset:31) (firstTokenOffset:31) (offset:31)
              element: #E1 T
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: contravariant
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F3
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F4
      typeParameters
        #E1 T
          firstFragment: #F5
          variance: covariant
      aliasedType: void Function(C<T>)
''');
  }

  test_functionTypeAlias_typeParameters_variance_contravariant() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef void F<T>(T a);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:29) (firstTokenOffset:16) (offset:29)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:31) (firstTokenOffset:31) (offset:31)
              element: #E0 T
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: contravariant
      aliasedType: void Function(T)
''');
  }

  test_functionTypeAlias_typeParameters_variance_contravariant2() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef void F1<T>(T a);
typedef F1<T> F2<T>();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F1 (nameOffset:29) (firstTokenOffset:16) (offset:29)
          element: <testLibrary>::@typeAlias::F1
          typeParameters
            #F2 T (nameOffset:32) (firstTokenOffset:32) (offset:32)
              element: #E0 T
        #F3 F2 (nameOffset:55) (firstTokenOffset:41) (offset:55)
          element: <testLibrary>::@typeAlias::F2
          typeParameters
            #F4 T (nameOffset:58) (firstTokenOffset:58) (offset:58)
              element: #E1 T
  typeAliases
    isSimplyBounded F1
      reference: <testLibrary>::@typeAlias::F1
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: contravariant
      aliasedType: void Function(T)
    isSimplyBounded F2
      reference: <testLibrary>::@typeAlias::F2
      firstFragment: #F3
      typeParameters
        #E1 T
          firstFragment: #F4
          variance: contravariant
      aliasedType: void Function(T) Function()
''');
  }

  test_functionTypeAlias_typeParameters_variance_contravariant3() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef F1<T> F2<T>();
typedef void F1<T>(T a);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F2 (nameOffset:30) (firstTokenOffset:16) (offset:30)
          element: <testLibrary>::@typeAlias::F2
          typeParameters
            #F2 T (nameOffset:33) (firstTokenOffset:33) (offset:33)
              element: #E0 T
        #F3 F1 (nameOffset:52) (firstTokenOffset:39) (offset:52)
          element: <testLibrary>::@typeAlias::F1
          typeParameters
            #F4 T (nameOffset:55) (firstTokenOffset:55) (offset:55)
              element: #E1 T
  typeAliases
    isSimplyBounded F2
      reference: <testLibrary>::@typeAlias::F2
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: contravariant
      aliasedType: void Function(T) Function()
    isSimplyBounded F1
      reference: <testLibrary>::@typeAlias::F1
      firstFragment: #F3
      typeParameters
        #E1 T
          firstFragment: #F4
          variance: contravariant
      aliasedType: void Function(T)
''');
  }

  test_functionTypeAlias_typeParameters_variance_covariant() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef T F<T>();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:26) (firstTokenOffset:16) (offset:26)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:28) (firstTokenOffset:28) (offset:28)
              element: #E0 T
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: covariant
      aliasedType: T Function()
''');
  }

  test_functionTypeAlias_typeParameters_variance_covariant2() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef List<T> F<T>();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:32) (firstTokenOffset:16) (offset:32)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:34) (firstTokenOffset:34) (offset:34)
              element: #E0 T
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: covariant
      aliasedType: List<T> Function()
''');
  }

  test_functionTypeAlias_typeParameters_variance_covariant3() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef T F1<T>();
typedef F1<T> F2<T>();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F1 (nameOffset:26) (firstTokenOffset:16) (offset:26)
          element: <testLibrary>::@typeAlias::F1
          typeParameters
            #F2 T (nameOffset:29) (firstTokenOffset:29) (offset:29)
              element: #E0 T
        #F3 F2 (nameOffset:49) (firstTokenOffset:35) (offset:49)
          element: <testLibrary>::@typeAlias::F2
          typeParameters
            #F4 T (nameOffset:52) (firstTokenOffset:52) (offset:52)
              element: #E1 T
  typeAliases
    isSimplyBounded F1
      reference: <testLibrary>::@typeAlias::F1
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: covariant
      aliasedType: T Function()
    isSimplyBounded F2
      reference: <testLibrary>::@typeAlias::F2
      firstFragment: #F3
      typeParameters
        #E1 T
          firstFragment: #F4
          variance: covariant
      aliasedType: T Function() Function()
''');
  }

  test_functionTypeAlias_typeParameters_variance_covariant4() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef void F1<T>(T a);
typedef void F2<T>(F1<T> a);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F1 (nameOffset:29) (firstTokenOffset:16) (offset:29)
          element: <testLibrary>::@typeAlias::F1
          typeParameters
            #F2 T (nameOffset:32) (firstTokenOffset:32) (offset:32)
              element: #E0 T
        #F3 F2 (nameOffset:54) (firstTokenOffset:41) (offset:54)
          element: <testLibrary>::@typeAlias::F2
          typeParameters
            #F4 T (nameOffset:57) (firstTokenOffset:57) (offset:57)
              element: #E1 T
  typeAliases
    isSimplyBounded F1
      reference: <testLibrary>::@typeAlias::F1
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: contravariant
      aliasedType: void Function(T)
    isSimplyBounded F2
      reference: <testLibrary>::@typeAlias::F2
      firstFragment: #F3
      typeParameters
        #E1 T
          firstFragment: #F4
          variance: covariant
      aliasedType: void Function(void Function(T))
''');
  }

  test_functionTypeAlias_typeParameters_variance_invariant() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef T F<T>(T a);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:26) (firstTokenOffset:16) (offset:26)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:28) (firstTokenOffset:28) (offset:28)
              element: #E0 T
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: invariant
      aliasedType: T Function(T)
''');
  }

  test_functionTypeAlias_typeParameters_variance_invariant2() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef T F1<T>();
typedef F1<T> F2<T>(T a);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F1 (nameOffset:26) (firstTokenOffset:16) (offset:26)
          element: <testLibrary>::@typeAlias::F1
          typeParameters
            #F2 T (nameOffset:29) (firstTokenOffset:29) (offset:29)
              element: #E0 T
        #F3 F2 (nameOffset:49) (firstTokenOffset:35) (offset:49)
          element: <testLibrary>::@typeAlias::F2
          typeParameters
            #F4 T (nameOffset:52) (firstTokenOffset:52) (offset:52)
              element: #E1 T
  typeAliases
    isSimplyBounded F1
      reference: <testLibrary>::@typeAlias::F1
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: covariant
      aliasedType: T Function()
    isSimplyBounded F2
      reference: <testLibrary>::@typeAlias::F2
      firstFragment: #F3
      typeParameters
        #E1 T
          firstFragment: #F4
          variance: invariant
      aliasedType: T Function() Function(T)
''');
  }

  test_functionTypeAlias_typeParameters_variance_unrelated() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef void F<T>(int a);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:29) (firstTokenOffset:16) (offset:29)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:31) (firstTokenOffset:31) (offset:31)
              element: #E0 T
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: unrelated
      aliasedType: void Function(int)
''');
  }

  test_genericTypeAlias_enclosingElements() async {
    var library = await buildLibrary(r'''
typedef F<T> = void Function<U>(int a);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: unrelated
      aliasedType: void Function<U>(int)
''');
  }

  test_genericTypeAlias_recursive() async {
    var library = await buildLibrary(r'''
typedef F<X extends F> = Function(F);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 X (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 X
  typeAliases
    hasSelfReference F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 X
          firstFragment: #F2
          bound: dynamic
          variance: unrelated
      aliasedType: dynamic Function(dynamic)
''');
  }

  test_new_typedef_function_notSimplyBounded_functionType_returnType() async {
    var library = await buildLibrary(r'''
typedef F = G Function();
typedef G = F Function();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
        #F2 G (nameOffset:34) (firstTokenOffset:26) (offset:34)
          element: <testLibrary>::@typeAlias::G
  typeAliases
    hasSelfReference F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      aliasedType: dynamic Function()
    hasSelfReference G
      reference: <testLibrary>::@typeAlias::G
      firstFragment: #F2
      aliasedType: dynamic Function()
''');
  }

  test_new_typedef_function_notSimplyBounded_functionType_returnType_viaInterfaceType() async {
    var library = await buildLibrary(r'''
typedef F = List<F> Function();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
  typeAliases
    hasSelfReference F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      aliasedType: List<dynamic> Function()
''');
  }

  test_new_typedef_function_notSimplyBounded_self() async {
    var library = await buildLibrary(r'''
typedef F<T extends F> = void Function();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
  typeAliases
    hasSelfReference F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          bound: dynamic
          variance: unrelated
      aliasedType: void Function()
''');
  }

  test_new_typedef_function_notSimplyBounded_simple_no_bounds() async {
    var library = await buildLibrary(r'''
typedef F<T> = void Function();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: unrelated
      aliasedType: void Function()
''');
  }

  test_new_typedef_function_notSimplyBounded_simple_non_generic() async {
    var library = await buildLibrary(r'''
typedef F = void Function();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      aliasedType: void Function()
''');
  }

  test_new_typedef_nonFunction_notSimplyBounded_self() async {
    var library = await buildLibrary(r'''
typedef F<T extends F> = List<int>;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
  typeAliases
    hasSelfReference F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          bound: dynamic
          variance: unrelated
      aliasedType: List<int>
''');
  }

  test_new_typedef_nonFunction_notSimplyBounded_viaInterfaceType() async {
    var library = await buildLibrary(r'''
typedef F = List<F>;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
  typeAliases
    hasSelfReference F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      aliasedType: List<dynamic>
''');
  }

  test_typeAlias_formalParameters_optional() async {
    var library = await buildLibrary(r'''
typedef A = void Function({int p});

void f(A a) {}
''');
    configuration.withFunctionTypeParameters = true;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
      functions
        #F2 isComplete isOriginDeclaration isStatic f (nameOffset:42) (firstTokenOffset:37) (offset:42)
          element: <testLibrary>::@function::f
          formalParameters
            #F3 requiredPositional isOriginDeclaration a (nameOffset:46) (firstTokenOffset:44) (offset:46)
              element: <testLibrary>::@function::f::@formalParameter::a
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      aliasedType: void Function({int p})
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F2
      formalParameters
        #E0 requiredPositional a
          firstFragment: #F3
          type: void Function({int p})
            alias: <testLibrary>::@typeAlias::A
      returnType: void
''');
  }

  test_typeAlias_parameter_typeParameters() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef void F(T a<T, U>(U u));
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:29) (firstTokenOffset:16) (offset:29)
          element: <testLibrary>::@typeAlias::F
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      aliasedType: void Function(T Function<T, U>(U))
''');
  }

  test_typeAlias_typeParameters_variance_beforeClass_inout() async {
    var library = await buildLibrary(r'''
typedef Alias<T> = void Function(C<T>);
class C<inout T> {}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:46) (firstTokenOffset:40) (offset:46)
          element: <testLibrary>::@class::C
          typeParameters
            #F2 T (nameOffset:54) (firstTokenOffset:48) (offset:54)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:46)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
      typeAliases
        #F4 Alias (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::Alias
          typeParameters
            #F5 T (nameOffset:14) (firstTokenOffset:14) (offset:14)
              element: #E1 T
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: invariant
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F3
  typeAliases
    isSimplyBounded Alias
      reference: <testLibrary>::@typeAlias::Alias
      firstFragment: #F4
      typeParameters
        #E1 T
          firstFragment: #F5
          variance: invariant
      aliasedType: void Function(C<T>)
''');
  }

  test_typeAlias_typeParameters_variance_beforeClassTypeAlias() async {
    var library = await buildLibrary(r'''
typedef Alias<T> = CTA<T>;
mixin M {}
class CTA<in T> = Object with M;
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 isMixinApplication class CTA (nameOffset:44) (firstTokenOffset:38) (offset:44)
          element: <testLibrary>::@class::CTA
          typeParameters
            #F2 T (nameOffset:51) (firstTokenOffset:48) (offset:51)
              element: #E0 T
          constructors
            #F3 isConst isOriginMixinApplication new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:44)
              element: <testLibrary>::@class::CTA::@constructor::new
              typeName: CTA
      mixins
        #F4 mixin M (nameOffset:33) (firstTokenOffset:27) (offset:33)
          element: <testLibrary>::@mixin::M
      typeAliases
        #F5 Alias (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::Alias
          typeParameters
            #F6 T (nameOffset:14) (firstTokenOffset:14) (offset:14)
              element: #E1 T
  classes
    isMixinApplication isSimplyBounded class CTA
      reference: <testLibrary>::@class::CTA
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: contravariant
      supertype: Object
      mixins
        M
      constructors
        hasEnclosingTypeParameterReference isConst isOriginMixinApplication new
          reference: <testLibrary>::@class::CTA::@constructor::new
          firstFragment: #F3
          constantInitializers
            SuperConstructorInvocation
              superKeyword: super @0
              argumentList: ArgumentList
                leftParenthesis: ( @0
                rightParenthesis: ) @0
              element: dart:core::@class::Object::@constructor::new
  mixins
    isSimplyBounded mixin M
      reference: <testLibrary>::@mixin::M
      firstFragment: #F4
      superclassConstraints
        Object
  typeAliases
    isSimplyBounded Alias
      reference: <testLibrary>::@typeAlias::Alias
      firstFragment: #F5
      typeParameters
        #E1 T
          firstFragment: #F6
          variance: contravariant
      aliasedType: CTA<T>
''');
  }

  test_typeAlias_typeParameters_variance_beforeCrossLibraryClass() async {
    newFile('$testPackageLibPath/a.dart', r'''
import 'test.dart';
typedef AliasA<T> = B<T>;
''');
    var library = await buildLibrary(r'''
import 'a.dart';
class B<in T> {}
typedef Alias<T> = AliasA<T>;
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart
      classes
        #F1 class B (nameOffset:23) (firstTokenOffset:17) (offset:23)
          element: <testLibrary>::@class::B
          typeParameters
            #F2 T (nameOffset:28) (firstTokenOffset:25) (offset:28)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:23)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
      typeAliases
        #F4 Alias (nameOffset:42) (firstTokenOffset:34) (offset:42)
          element: <testLibrary>::@typeAlias::Alias
          typeParameters
            #F5 T (nameOffset:48) (firstTokenOffset:48) (offset:48)
              element: #E1 T
  classes
    isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: contravariant
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F3
  typeAliases
    isSimplyBounded Alias
      reference: <testLibrary>::@typeAlias::Alias
      firstFragment: #F4
      typeParameters
        #E1 T
          firstFragment: #F5
          variance: contravariant
      aliasedType: B<T>
        alias: package:test/a.dart::@typeAlias::AliasA
          typeArguments
            T
''');
  }

  test_typeAlias_typeParameters_variance_beforeDeclaration() async {
    var library = await buildLibrary(r'''
typedef AliasClass<T> = C<T>;
typedef AliasEnum<T> = E<T>;
typedef AliasExtensionType<T> = ET<T>;
typedef AliasMixin<T> = M<T>;

class C<in T> {}
enum E<in T> { v }
extension type ET<in T>(Object? it) {}
mixin M<in T> {}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:135) (firstTokenOffset:129) (offset:135)
          element: <testLibrary>::@class::C
          typeParameters
            #F2 T (nameOffset:140) (firstTokenOffset:137) (offset:140)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:135)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
      enums
        #F4 enum E (nameOffset:151) (firstTokenOffset:146) (offset:151)
          element: <testLibrary>::@enum::E
          typeParameters
            #F5 T (nameOffset:156) (firstTokenOffset:153) (offset:156)
              element: #E1 T
          fields
            #F6 hasImplicitType hasInitializer isConst isEnumConstant isOriginDeclaration isStatic v (nameOffset:161) (firstTokenOffset:161) (offset:161)
              element: <testLibrary>::@enum::E::@field::v
              constantInitializer2: expression_0
                TypeQualifiedConstructorInvocation
                  constructorReference: ConstructorReference2
                    typeReference: ConstructorTypeReference
                      name: E @-1
                      element: <testLibrary>::@enum::E
                      type: E<dynamic>
                    element: SubstitutedConstructorElementImpl
                      baseElement: <testLibrary>::@enum::E::@constructor::new
                      substitution: {T: dynamic}
                  argumentList: ArgumentList
                    leftParenthesis: ( @0
                    rightParenthesis: ) @0
                  staticType: E<dynamic>
              constantInitializer: expression_1
                InstanceCreationExpression
                  constructorName: ConstructorName
                    type: NamedType
                      name: E @-1
                      element: <testLibrary>::@enum::E
                      type: E<dynamic>
                    element: SubstitutedConstructorElementImpl
                      baseElement: <testLibrary>::@enum::E::@constructor::new
                      substitution: {T: dynamic}
                  argumentList: ArgumentList
                    leftParenthesis: ( @0
                    rightParenthesis: ) @0
                  staticType: E<dynamic>
              inducedGetter: #F7
            #F8 isConst isOriginEnumValues isStatic values (nameOffset:<null>) (firstTokenOffset:<null>) (offset:151)
              element: <testLibrary>::@enum::E::@field::values
              constantInitializer2: expression_2
                ListLiteral
                  leftBracket: [ @0
                  elements2
                    UnqualifiedNameExpression
                      name: v @-1
                      resolution: GetterInvocationResolution
                        element: <testLibrary>::@enum::E::@getter::v
                        type: E<dynamic>
                      staticType: E<dynamic>
                  elements(v1)
                    SimpleIdentifier
                      token: v @-1
                      element: <testLibrary>::@enum::E::@getter::v
                      staticType: E<dynamic>
                  rightBracket: ] @0
                  staticType: List<E<dynamic>>
              inducedGetter: #F9
          constructors
            #F10 isConst isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:151)
              element: <testLibrary>::@enum::E::@constructor::new
              typeName: E
          getters
            #F7 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:161)
              element: <testLibrary>::@enum::E::@getter::v
              inducingVariable: #F6
            #F9 isComplete isOriginVariable isStatic values (nameOffset:<null>) (firstTokenOffset:<null>) (offset:151)
              element: <testLibrary>::@enum::E::@getter::values
              inducingVariable: #F8
      extensionTypes
        #F11 extension type ET (nameOffset:180) (firstTokenOffset:165) (offset:180)
          element: <testLibrary>::@extensionType::ET
          typeParameters
            #F12 T (nameOffset:186) (firstTokenOffset:183) (offset:186)
              element: #E2 T
          fields
            #F13 isFinal isOriginDeclaringFormalParameter it (nameOffset:<null>) (firstTokenOffset:<null>) (offset:180)
              element: <testLibrary>::@extensionType::ET::@field::it
              inducedGetter: #F14
          constructors
            #F15 isComplete isOriginDeclaration isPrimary new (nameOffset:<null>) (firstTokenOffset:180) (offset:180)
              element: <testLibrary>::@extensionType::ET::@constructor::new
              typeName: ET
              typeNameOffset: 180
              primaryHeaderCodeRange: 188 + 12
              formalParameters
                #F16 requiredPositional isDeclaring isFinal isOriginDeclaration this.it (nameOffset:197) (firstTokenOffset:189) (offset:197)
                  element: <testLibrary>::@extensionType::ET::@constructor::new::@formalParameter::it
          getters
            #F14 isComplete isOriginVariable it (nameOffset:<null>) (firstTokenOffset:<null>) (offset:180)
              element: <testLibrary>::@extensionType::ET::@getter::it
              inducingVariable: #F13
      mixins
        #F17 mixin M (nameOffset:210) (firstTokenOffset:204) (offset:210)
          element: <testLibrary>::@mixin::M
          typeParameters
            #F18 T (nameOffset:215) (firstTokenOffset:212) (offset:215)
              element: #E3 T
      typeAliases
        #F19 AliasClass (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::AliasClass
          typeParameters
            #F20 T (nameOffset:19) (firstTokenOffset:19) (offset:19)
              element: #E4 T
        #F21 AliasEnum (nameOffset:38) (firstTokenOffset:30) (offset:38)
          element: <testLibrary>::@typeAlias::AliasEnum
          typeParameters
            #F22 T (nameOffset:48) (firstTokenOffset:48) (offset:48)
              element: #E5 T
        #F23 AliasExtensionType (nameOffset:67) (firstTokenOffset:59) (offset:67)
          element: <testLibrary>::@typeAlias::AliasExtensionType
          typeParameters
            #F24 T (nameOffset:86) (firstTokenOffset:86) (offset:86)
              element: #E6 T
        #F25 AliasMixin (nameOffset:106) (firstTokenOffset:98) (offset:106)
          element: <testLibrary>::@typeAlias::AliasMixin
          typeParameters
            #F26 T (nameOffset:117) (firstTokenOffset:117) (offset:117)
              element: #E7 T
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: contravariant
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F3
  enums
    isSimplyBounded enum E
      reference: <testLibrary>::@enum::E
      firstFragment: #F4
      typeParameters
        #E1 T
          firstFragment: #F5
          variance: contravariant
      supertype: Enum
      fields
        hasImplicitType hasInitializer isConst isEnumConstant isOriginDeclaration isStatic isTypeInferredFromInitializer v
          reference: <testLibrary>::@enum::E::@field::v
          firstFragment: #F6
          type: E<dynamic>
          constantInitializer2: expression_0
          constantInitializer: expression_1
          getter: <testLibrary>::@enum::E::@getter::v
        isConst isOriginEnumValues isStatic values
          reference: <testLibrary>::@enum::E::@field::values
          firstFragment: #F8
          type: List<E<dynamic>>
          constantInitializer2: expression_2
          getter: <testLibrary>::@enum::E::@getter::values
      constructors
        hasEnclosingTypeParameterReference isConst isOriginImplicitDefault new
          reference: <testLibrary>::@enum::E::@constructor::new
          firstFragment: #F10
          superConstructor: dart:core::@class::Enum::@constructor::new
      getters
        isOriginVariable isStatic v
          reference: <testLibrary>::@enum::E::@getter::v
          firstFragment: #F7
          returnType: E<dynamic>
          variable: <testLibrary>::@enum::E::@field::v
        isOriginVariable isStatic values
          reference: <testLibrary>::@enum::E::@getter::values
          firstFragment: #F9
          returnType: List<E<dynamic>>
          variable: <testLibrary>::@enum::E::@field::values
  extensionTypes
    isSimplyBounded extension type ET
      reference: <testLibrary>::@extensionType::ET
      firstFragment: #F11
      typeParameters
        #E2 T
          firstFragment: #F12
          variance: contravariant
      representation: <testLibrary>::@extensionType::ET::@field::it
      primaryConstructor: <testLibrary>::@extensionType::ET::@constructor::new
      typeErasure: Object?
      fields
        isFinal isOriginDeclaringFormalParameter it
          reference: <testLibrary>::@extensionType::ET::@field::it
          firstFragment: #F13
          type: Object?
          getter: <testLibrary>::@extensionType::ET::@getter::it
          declaringFormalParameter: <testLibrary>::@extensionType::ET::@constructor::new::@formalParameter::it
      constructors
        hasEnclosingTypeParameterReference isExtensionTypeMember isOriginDeclaration isPrimary new
          reference: <testLibrary>::@extensionType::ET::@constructor::new
          firstFragment: #F15
          formalParameters
            #E8 requiredPositional isDeclaring isFinal this.it
              firstFragment: #F16
              type: Object?
              field: <testLibrary>::@extensionType::ET::@field::it
      getters
        isExtensionTypeMember isOriginVariable it
          reference: <testLibrary>::@extensionType::ET::@getter::it
          firstFragment: #F14
          returnType: Object?
          variable: <testLibrary>::@extensionType::ET::@field::it
  mixins
    isSimplyBounded mixin M
      reference: <testLibrary>::@mixin::M
      firstFragment: #F17
      typeParameters
        #E3 T
          firstFragment: #F18
          variance: contravariant
      superclassConstraints
        Object
  typeAliases
    isSimplyBounded AliasClass
      reference: <testLibrary>::@typeAlias::AliasClass
      firstFragment: #F19
      typeParameters
        #E4 T
          firstFragment: #F20
          variance: contravariant
      aliasedType: C<T>
    isSimplyBounded AliasEnum
      reference: <testLibrary>::@typeAlias::AliasEnum
      firstFragment: #F21
      typeParameters
        #E5 T
          firstFragment: #F22
          variance: contravariant
      aliasedType: E<T>
    isSimplyBounded AliasExtensionType
      reference: <testLibrary>::@typeAlias::AliasExtensionType
      firstFragment: #F23
      typeParameters
        #E6 T
          firstFragment: #F24
          variance: contravariant
      aliasedType: ET<T>
    isSimplyBounded AliasMixin
      reference: <testLibrary>::@typeAlias::AliasMixin
      firstFragment: #F25
      typeParameters
        #E7 T
          firstFragment: #F26
          variance: contravariant
      aliasedType: M<T>
''');
  }

  test_typeAlias_typeParameters_variance_beforePartClass() async {
    newFile('$testPackageLibPath/a.dart', r'''
part of 'test.dart';
class C<in T> {}
''');
    var library = await buildLibrary(r'''
part 'a.dart';
typedef Alias<T> = C<T>;
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      nextFragment: #F1
      parts
        part_0
          uri: package:test/a.dart
          partKeywordOffset: 0
          unit: #F1
      typeAliases
        #F2 Alias (nameOffset:23) (firstTokenOffset:15) (offset:23)
          element: <testLibrary>::@typeAlias::Alias
          typeParameters
            #F3 T (nameOffset:29) (firstTokenOffset:29) (offset:29)
              element: #E0 T
    #F1 package:test/a.dart
      element: <testLibrary>
      enclosingFragment: #F0
      previousFragment: #F0
      classes
        #F4 class C (nameOffset:27) (firstTokenOffset:21) (offset:27)
          element: <testLibrary>::@class::C
          typeParameters
            #F5 T (nameOffset:32) (firstTokenOffset:29) (offset:32)
              element: #E1 T
          constructors
            #F6 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:27)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F4
      typeParameters
        #E1 T
          firstFragment: #F5
          variance: contravariant
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F6
  typeAliases
    isSimplyBounded Alias
      reference: <testLibrary>::@typeAlias::Alias
      firstFragment: #F2
      typeParameters
        #E0 T
          firstFragment: #F3
          variance: contravariant
      aliasedType: C<T>
''');
  }

  test_typeAlias_typeParameters_variance_function_contravariant() async {
    var library = await buildLibrary(r'''
typedef F<T> = void Function(T);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: contravariant
      aliasedType: void Function(T)
''');
  }

  test_typeAlias_typeParameters_variance_function_contravariant2() async {
    var library = await buildLibrary(r'''
typedef F1<T> = void Function(T);
typedef F2<T> = F1<T> Function();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F1 (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F1
          typeParameters
            #F2 T (nameOffset:11) (firstTokenOffset:11) (offset:11)
              element: #E0 T
        #F3 F2 (nameOffset:42) (firstTokenOffset:34) (offset:42)
          element: <testLibrary>::@typeAlias::F2
          typeParameters
            #F4 T (nameOffset:45) (firstTokenOffset:45) (offset:45)
              element: #E1 T
  typeAliases
    isSimplyBounded F1
      reference: <testLibrary>::@typeAlias::F1
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: contravariant
      aliasedType: void Function(T)
    isSimplyBounded F2
      reference: <testLibrary>::@typeAlias::F2
      firstFragment: #F3
      typeParameters
        #E1 T
          firstFragment: #F4
          variance: contravariant
      aliasedType: void Function(T) Function()
''');
  }

  test_typeAlias_typeParameters_variance_function_covariant() async {
    var library = await buildLibrary(r'''
typedef F<T> = T Function();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: covariant
      aliasedType: T Function()
''');
  }

  test_typeAlias_typeParameters_variance_function_covariant2() async {
    var library = await buildLibrary(r'''
typedef F<T> = List<T> Function();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: covariant
      aliasedType: List<T> Function()
''');
  }

  test_typeAlias_typeParameters_variance_function_covariant3() async {
    var library = await buildLibrary(r'''
typedef F1<T> = T Function();
typedef F2<T> = F1<T> Function();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F1 (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F1
          typeParameters
            #F2 T (nameOffset:11) (firstTokenOffset:11) (offset:11)
              element: #E0 T
        #F3 F2 (nameOffset:38) (firstTokenOffset:30) (offset:38)
          element: <testLibrary>::@typeAlias::F2
          typeParameters
            #F4 T (nameOffset:41) (firstTokenOffset:41) (offset:41)
              element: #E1 T
  typeAliases
    isSimplyBounded F1
      reference: <testLibrary>::@typeAlias::F1
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: covariant
      aliasedType: T Function()
    isSimplyBounded F2
      reference: <testLibrary>::@typeAlias::F2
      firstFragment: #F3
      typeParameters
        #E1 T
          firstFragment: #F4
          variance: covariant
      aliasedType: T Function() Function()
''');
  }

  test_typeAlias_typeParameters_variance_function_covariant4() async {
    var library = await buildLibrary(r'''
typedef F1<T> = void Function(T);
typedef F2<T> = void Function(F1<T>);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F1 (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F1
          typeParameters
            #F2 T (nameOffset:11) (firstTokenOffset:11) (offset:11)
              element: #E0 T
        #F3 F2 (nameOffset:42) (firstTokenOffset:34) (offset:42)
          element: <testLibrary>::@typeAlias::F2
          typeParameters
            #F4 T (nameOffset:45) (firstTokenOffset:45) (offset:45)
              element: #E1 T
  typeAliases
    isSimplyBounded F1
      reference: <testLibrary>::@typeAlias::F1
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: contravariant
      aliasedType: void Function(T)
    isSimplyBounded F2
      reference: <testLibrary>::@typeAlias::F2
      firstFragment: #F3
      typeParameters
        #E1 T
          firstFragment: #F4
          variance: covariant
      aliasedType: void Function(void Function(T))
''');
  }

  test_typeAlias_typeParameters_variance_function_invalid() async {
    var library = await buildLibrary(r'''
class A {}

typedef F<T> = void Function(A<int>);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::A
          constructors
            #F2 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
      typeAliases
        #F3 F (nameOffset:20) (firstTokenOffset:12) (offset:20)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F4 T (nameOffset:22) (firstTokenOffset:22) (offset:22)
              element: #E0 T
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F3
      typeParameters
        #E0 T
          firstFragment: #F4
          variance: unrelated
      aliasedType: void Function(A)
''');
  }

  test_typeAlias_typeParameters_variance_function_invalid2() async {
    var library = await buildLibrary(r'''
typedef F = void Function();
typedef G<T> = void Function(F<int>);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
        #F2 G (nameOffset:37) (firstTokenOffset:29) (offset:37)
          element: <testLibrary>::@typeAlias::G
          typeParameters
            #F3 T (nameOffset:39) (firstTokenOffset:39) (offset:39)
              element: #E0 T
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      aliasedType: void Function()
    isSimplyBounded G
      reference: <testLibrary>::@typeAlias::G
      firstFragment: #F2
      typeParameters
        #E0 T
          firstFragment: #F3
          variance: unrelated
      aliasedType: void Function(void Function())
''');
  }

  test_typeAlias_typeParameters_variance_function_invariant() async {
    var library = await buildLibrary(r'''
typedef F<T> = T Function(T);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: invariant
      aliasedType: T Function(T)
''');
  }

  test_typeAlias_typeParameters_variance_function_invariant2() async {
    var library = await buildLibrary(r'''
typedef F1<T> = T Function();
typedef F2<T> = F1<T> Function(T);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F1 (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F1
          typeParameters
            #F2 T (nameOffset:11) (firstTokenOffset:11) (offset:11)
              element: #E0 T
        #F3 F2 (nameOffset:38) (firstTokenOffset:30) (offset:38)
          element: <testLibrary>::@typeAlias::F2
          typeParameters
            #F4 T (nameOffset:41) (firstTokenOffset:41) (offset:41)
              element: #E1 T
  typeAliases
    isSimplyBounded F1
      reference: <testLibrary>::@typeAlias::F1
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: covariant
      aliasedType: T Function()
    isSimplyBounded F2
      reference: <testLibrary>::@typeAlias::F2
      firstFragment: #F3
      typeParameters
        #E1 T
          firstFragment: #F4
          variance: invariant
      aliasedType: T Function() Function(T)
''');
  }

  test_typeAlias_typeParameters_variance_function_unrelated() async {
    var library = await buildLibrary(r'''
typedef F<T> = void Function(int);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: unrelated
      aliasedType: void Function(int)
''');
  }

  test_typeAlias_typeParameters_variance_interface_contravariant() async {
    var library = await buildLibrary(r'''
typedef A<T> = List<void Function(T)>;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: contravariant
      aliasedType: List<void Function(T)>
''');
  }

  test_typeAlias_typeParameters_variance_interface_contravariant2() async {
    var library = await buildLibrary(r'''
typedef A<T> = void Function(T);
typedef B<T> = List<A<T>>;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
        #F3 B (nameOffset:41) (firstTokenOffset:33) (offset:41)
          element: <testLibrary>::@typeAlias::B
          typeParameters
            #F4 T (nameOffset:43) (firstTokenOffset:43) (offset:43)
              element: #E1 T
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: contravariant
      aliasedType: void Function(T)
    isSimplyBounded B
      reference: <testLibrary>::@typeAlias::B
      firstFragment: #F3
      typeParameters
        #E1 T
          firstFragment: #F4
          variance: contravariant
      aliasedType: List<void Function(T)>
''');
  }

  test_typeAlias_typeParameters_variance_interface_covariant() async {
    var library = await buildLibrary(r'''
typedef A<T> = List<T>;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: covariant
      aliasedType: List<T>
''');
  }

  test_typeAlias_typeParameters_variance_interface_covariant2() async {
    var library = await buildLibrary(r'''
typedef A<T> = Map<int, T>;
typedef B<T> = List<A<T>>;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
        #F3 B (nameOffset:36) (firstTokenOffset:28) (offset:36)
          element: <testLibrary>::@typeAlias::B
          typeParameters
            #F4 T (nameOffset:38) (firstTokenOffset:38) (offset:38)
              element: #E1 T
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: covariant
      aliasedType: Map<int, T>
    isSimplyBounded B
      reference: <testLibrary>::@typeAlias::B
      firstFragment: #F3
      typeParameters
        #E1 T
          firstFragment: #F4
          variance: covariant
      aliasedType: List<Map<int, T>>
''');
  }

  test_typeAlias_typeParameters_variance_record_contravariant() async {
    var library = await buildLibrary(r'''
typedef A<T> = (void Function(T), int);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: contravariant
      aliasedType: (void Function(T), int)
''');
  }

  test_typeAlias_typeParameters_variance_record_contravariant2() async {
    var library = await buildLibrary(r'''
typedef A<T> = (void Function(T), int);
typedef B<T> = List<A<T>>;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
        #F3 B (nameOffset:48) (firstTokenOffset:40) (offset:48)
          element: <testLibrary>::@typeAlias::B
          typeParameters
            #F4 T (nameOffset:50) (firstTokenOffset:50) (offset:50)
              element: #E1 T
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: contravariant
      aliasedType: (void Function(T), int)
    isSimplyBounded B
      reference: <testLibrary>::@typeAlias::B
      firstFragment: #F3
      typeParameters
        #E1 T
          firstFragment: #F4
          variance: contravariant
      aliasedType: List<(void Function(T), int)>
''');
  }

  test_typeAlias_typeParameters_variance_record_covariant() async {
    var library = await buildLibrary(r'''
typedef A<T> = (T, int);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: covariant
      aliasedType: (T, int)
''');
  }

  test_typeAlias_typeParameters_variance_record_invariant() async {
    var library = await buildLibrary(r'''
typedef A<T> = (T Function(T), int);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: invariant
      aliasedType: (T Function(T), int)
''');
  }

  test_typeAlias_typeParameters_variance_record_unrelated() async {
    var library = await buildLibrary(r'''
typedef A<T> = (int, String);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: unrelated
      aliasedType: (int, String)
''');
  }

  test_typedef_function_generic() async {
    var library = await buildLibrary(r'''
typedef F<T> = int Function<S>(List<S> list, num Function<A>(A), T);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: contravariant
      aliasedType: int Function<S>(List<S>, num Function<A>(A), T)
''');
  }

  test_typedef_function_generic_asFieldType() async {
    var library = await buildLibrary(r'''
typedef Foo<S> = S Function<T>(T x);

class A {
  Foo<int> f;
}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:44) (firstTokenOffset:38) (offset:44)
          element: <testLibrary>::@class::A
          fields
            #F2 isOriginDeclaration f (nameOffset:59) (firstTokenOffset:59) (offset:59)
              element: <testLibrary>::@class::A::@field::f
              inducedGetter: #F3
              inducedSetter: #F4
          constructors
            #F5 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:44)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
          getters
            #F3 isComplete isOriginVariable f (nameOffset:<null>) (firstTokenOffset:<null>) (offset:59)
              element: <testLibrary>::@class::A::@getter::f
              inducingVariable: #F2
          setters
            #F4 isComplete isOriginVariable f (nameOffset:<null>) (firstTokenOffset:<null>) (offset:59)
              element: <testLibrary>::@class::A::@setter::f
              inducingVariable: #F2
              formalParameters
                #F6 requiredPositional value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:59)
                  element: <testLibrary>::@class::A::@setter::f::@formalParameter::value
      typeAliases
        #F7 Foo (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::Foo
          typeParameters
            #F8 S (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: #E0 S
  classes
    hasNonFinalField isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      fields
        isOriginDeclaration f
          reference: <testLibrary>::@class::A::@field::f
          firstFragment: #F2
          type: int Function<T>(T)
            alias: <testLibrary>::@typeAlias::Foo
              typeArguments
                int
          getter: <testLibrary>::@class::A::@getter::f
          setter: <testLibrary>::@class::A::@setter::f
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F5
      getters
        isOriginVariable f
          reference: <testLibrary>::@class::A::@getter::f
          firstFragment: #F3
          returnType: int Function<T>(T)
            alias: <testLibrary>::@typeAlias::Foo
              typeArguments
                int
          variable: <testLibrary>::@class::A::@field::f
      setters
        isOriginVariable f
          reference: <testLibrary>::@class::A::@setter::f
          firstFragment: #F4
          formalParameters
            #E1 requiredPositional value
              firstFragment: #F6
              type: int Function<T>(T)
                alias: <testLibrary>::@typeAlias::Foo
                  typeArguments
                    int
          returnType: void
          variable: <testLibrary>::@class::A::@field::f
  typeAliases
    isSimplyBounded Foo
      reference: <testLibrary>::@typeAlias::Foo
      firstFragment: #F7
      typeParameters
        #E0 S
          firstFragment: #F8
          variance: covariant
      aliasedType: S Function<T>(T)
''');
  }

  test_typedef_function_notSimplyBounded_dependency_via_param_type_name_included() async {
    // F is considered "not simply bounded" because it expands to a type that
    // refers to C, which is not simply bounded.
    var library = await buildLibrary(r'''
typedef F = void Function(C c);

class C<T extends C<T>> {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:39) (firstTokenOffset:33) (offset:39)
          element: <testLibrary>::@class::C
          typeParameters
            #F2 T (nameOffset:41) (firstTokenOffset:41) (offset:41)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:39)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
      typeAliases
        #F4 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
  classes
    class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          bound: C<T>
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F3
  typeAliases
    F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F4
      aliasedType: void Function(C<C<dynamic>>)
''');
  }

  test_typedef_function_notSimplyBounded_dependency_via_param_type_name_omitted() async {
    // F is considered "not simply bounded" because it expands to a type that
    // refers to C, which is not simply bounded.
    var library = await buildLibrary(r'''
typedef F = void Function(C);

class C<T extends C<T>> {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:37) (firstTokenOffset:31) (offset:37)
          element: <testLibrary>::@class::C
          typeParameters
            #F2 T (nameOffset:39) (firstTokenOffset:39) (offset:39)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:37)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
      typeAliases
        #F4 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
  classes
    class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          bound: C<T>
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F3
  typeAliases
    F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F4
      aliasedType: void Function(C<C<dynamic>>)
''');
  }

  test_typedef_function_notSimplyBounded_dependency_via_return_type() async {
    // F is considered "not simply bounded" because it expands to a type that
    // refers to C, which is not simply bounded.
    var library = await buildLibrary(r'''
typedef F = C Function();

class C<T extends C<T>> {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:33) (firstTokenOffset:27) (offset:33)
          element: <testLibrary>::@class::C
          typeParameters
            #F2 T (nameOffset:35) (firstTokenOffset:35) (offset:35)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:33)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
      typeAliases
        #F4 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
  classes
    class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          bound: C<T>
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F3
  typeAliases
    F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F4
      aliasedType: C<C<dynamic>> Function()
''');
  }

  test_typedef_function_typeParameters_f_bound_simple() async {
    var library = await buildLibrary(r'''
typedef F<T extends U, U> = U Function(T t);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
            #F3 U (nameOffset:23) (firstTokenOffset:23) (offset:23)
              element: #E1 U
  typeAliases
    F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          bound: U
          variance: contravariant
        #E1 U
          firstFragment: #F3
          variance: covariant
      aliasedType: U Function(T)
''');
  }

  test_typedef_legacy_documented() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
// Extra comment so doc comment offset != 0
/**
 * Docs
 */
typedef F();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:84) (firstTokenOffset:60) (offset:84)
          element: <testLibrary>::@typeAlias::F
          documentationComment: /**\n * Docs\n */
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      documentationComment: /**\n * Docs\n */
      aliasedType: dynamic Function()
''');
  }

  test_typedef_legacy_notSimplyBounded_dependency_via_param_type() async {
    // F is considered "not simply bounded" because it expands to a type that
    // refers to C, which is not simply bounded.
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef void F(C c);

class C<T extends C<T>> {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:44) (firstTokenOffset:38) (offset:44)
          element: <testLibrary>::@class::C
          typeParameters
            #F2 T (nameOffset:46) (firstTokenOffset:46) (offset:46)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:44)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
      typeAliases
        #F4 F (nameOffset:29) (firstTokenOffset:16) (offset:29)
          element: <testLibrary>::@typeAlias::F
  classes
    class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          bound: C<T>
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F3
  typeAliases
    F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F4
      aliasedType: void Function(C<C<dynamic>>)
''');
  }

  test_typedef_legacy_notSimplyBounded_dependency_via_return_type() async {
    // F is considered "not simply bounded" because it expands to a type that
    // refers to C, which is not simply bounded.
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef C F();

class C<T extends C<T>> {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:38) (firstTokenOffset:32) (offset:38)
          element: <testLibrary>::@class::C
          typeParameters
            #F2 T (nameOffset:40) (firstTokenOffset:40) (offset:40)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:38)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
      typeAliases
        #F4 F (nameOffset:26) (firstTokenOffset:16) (offset:26)
          element: <testLibrary>::@typeAlias::F
  classes
    class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          bound: C<T>
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F3
  typeAliases
    F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F4
      aliasedType: C<C<dynamic>> Function()
''');
  }

  test_typedef_legacy_notSimplyBounded_self() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef void F<T extends F>();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:29) (firstTokenOffset:16) (offset:29)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:31) (firstTokenOffset:31) (offset:31)
              element: #E0 T
  typeAliases
    hasSelfReference F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          bound: dynamic
          variance: unrelated
      aliasedType: void Function()
''');
  }

  test_typedef_legacy_notSimplyBounded_simple_because_non_generic() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef void F();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:29) (firstTokenOffset:16) (offset:29)
          element: <testLibrary>::@typeAlias::F
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      aliasedType: void Function()
''');
  }

  test_typedef_legacy_notSimplyBounded_simple_no_bounds() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef void F<T>();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:29) (firstTokenOffset:16) (offset:29)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:31) (firstTokenOffset:31) (offset:31)
              element: #E0 T
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: unrelated
      aliasedType: void Function()
''');
  }

  test_typedef_legacy_parameter_hasImplicitType() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef void F(int a, b, [int c, d]);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:29) (firstTokenOffset:16) (offset:29)
          element: <testLibrary>::@typeAlias::F
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      aliasedType: void Function(int, dynamic, [int, dynamic])
''');
  }

  test_typedef_legacy_parameter_parameters() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef F(g(x, y));
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:24) (firstTokenOffset:16) (offset:24)
          element: <testLibrary>::@typeAlias::F
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      aliasedType: dynamic Function(dynamic Function(dynamic, dynamic))
''');
  }

  test_typedef_legacy_parameter_parameters_in_generic_class() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef F<A, B>(A g(B x));
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:24) (firstTokenOffset:16) (offset:24)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 A (nameOffset:26) (firstTokenOffset:26) (offset:26)
              element: #E0 A
            #F3 B (nameOffset:29) (firstTokenOffset:29) (offset:29)
              element: #E1 B
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 A
          firstFragment: #F2
          variance: contravariant
        #E1 B
          firstFragment: #F3
          variance: covariant
      aliasedType: dynamic Function(A Function(B))
''');
  }

  test_typedef_legacy_parameter_return_type() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef F(int g());
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:24) (firstTokenOffset:16) (offset:24)
          element: <testLibrary>::@typeAlias::F
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      aliasedType: dynamic Function(int Function())
''');
  }

  test_typedef_legacy_parameter_type() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef F(int i);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:24) (firstTokenOffset:16) (offset:24)
          element: <testLibrary>::@typeAlias::F
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      aliasedType: dynamic Function(int)
''');
  }

  test_typedef_legacy_parameter_type_generic() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef F<T>(T t);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:24) (firstTokenOffset:16) (offset:24)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:26) (firstTokenOffset:26) (offset:26)
              element: #E0 T
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: contravariant
      aliasedType: dynamic Function(T)
''');
  }

  test_typedef_legacy_parameters() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef F(x, y);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:24) (firstTokenOffset:16) (offset:24)
          element: <testLibrary>::@typeAlias::F
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      aliasedType: dynamic Function(dynamic, dynamic)
''');
  }

  test_typedef_legacy_parameters_named() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef F({y, z, x});
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:24) (firstTokenOffset:16) (offset:24)
          element: <testLibrary>::@typeAlias::F
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      aliasedType: dynamic Function({dynamic x, dynamic y, dynamic z})
''');
  }

  test_typedef_legacy_return_type() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef int F();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:28) (firstTokenOffset:16) (offset:28)
          element: <testLibrary>::@typeAlias::F
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      aliasedType: int Function()
''');
  }

  test_typedef_legacy_return_type_generic() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef T F<T>();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:26) (firstTokenOffset:16) (offset:26)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:28) (firstTokenOffset:28) (offset:28)
              element: #E0 T
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: covariant
      aliasedType: T Function()
''');
  }

  test_typedef_legacy_return_type_implicit() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef F();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:24) (firstTokenOffset:16) (offset:24)
          element: <testLibrary>::@typeAlias::F
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      aliasedType: dynamic Function()
''');
  }

  test_typedef_legacy_return_type_void() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef void F();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:29) (firstTokenOffset:16) (offset:29)
          element: <testLibrary>::@typeAlias::F
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      aliasedType: void Function()
''');
  }

  test_typedef_legacy_typeParameters() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef U F<T, U>(T t);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:26) (firstTokenOffset:16) (offset:26)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:28) (firstTokenOffset:28) (offset:28)
              element: #E0 T
            #F3 U (nameOffset:31) (firstTokenOffset:31) (offset:31)
              element: #E1 U
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: contravariant
        #E1 U
          firstFragment: #F3
          variance: covariant
      aliasedType: U Function(T)
''');
  }

  test_typedef_legacy_typeParameters_bound() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef U F<T extends Object, U extends D>(T t);

class D {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class D (nameOffset:72) (firstTokenOffset:66) (offset:72)
          element: <testLibrary>::@class::D
          constructors
            #F2 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:72)
              element: <testLibrary>::@class::D::@constructor::new
              typeName: D
      typeAliases
        #F3 F (nameOffset:26) (firstTokenOffset:16) (offset:26)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F4 T (nameOffset:28) (firstTokenOffset:28) (offset:28)
              element: #E0 T
            #F5 U (nameOffset:46) (firstTokenOffset:46) (offset:46)
              element: #E1 U
  classes
    isSimplyBounded class D
      reference: <testLibrary>::@class::D
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::D::@constructor::new
          firstFragment: #F2
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F3
      typeParameters
        #E0 T
          firstFragment: #F4
          bound: Object
          variance: contravariant
        #E1 U
          firstFragment: #F5
          bound: D
          variance: covariant
      aliasedType: U Function(T)
''');
  }

  test_typedef_legacy_typeParameters_bound_recursive() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef void F<T extends F>();
''');
    // Typedefs cannot reference themselves.
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:29) (firstTokenOffset:16) (offset:29)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:31) (firstTokenOffset:31) (offset:31)
              element: #E0 T
  typeAliases
    hasSelfReference F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          bound: dynamic
          variance: unrelated
      aliasedType: void Function()
''');
  }

  test_typedef_legacy_typeParameters_bound_recursive2() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef void F<T extends List<F>>();
''');
    // Typedefs cannot reference themselves.
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:29) (firstTokenOffset:16) (offset:29)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:31) (firstTokenOffset:31) (offset:31)
              element: #E0 T
  typeAliases
    hasSelfReference F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          bound: List<dynamic>
          variance: unrelated
      aliasedType: void Function()
''');
  }

  test_typedef_legacy_typeParameters_f_bound_complex() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef U F<T extends List<U>, U>(T t);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:26) (firstTokenOffset:16) (offset:26)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:28) (firstTokenOffset:28) (offset:28)
              element: #E0 T
            #F3 U (nameOffset:47) (firstTokenOffset:47) (offset:47)
              element: #E1 U
  typeAliases
    F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          bound: List<U>
          variance: contravariant
        #E1 U
          firstFragment: #F3
          variance: covariant
      aliasedType: U Function(T)
''');
  }

  test_typedef_legacy_typeParameters_f_bound_simple() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef U F<T extends U, U>(T t);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:26) (firstTokenOffset:16) (offset:26)
          element: <testLibrary>::@typeAlias::F
          typeParameters
            #F2 T (nameOffset:28) (firstTokenOffset:28) (offset:28)
              element: #E0 T
            #F3 U (nameOffset:41) (firstTokenOffset:41) (offset:41)
              element: #E1 U
  typeAliases
    F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          bound: U
          variance: contravariant
        #E1 U
          firstFragment: #F3
          variance: covariant
      aliasedType: U Function(T)
''');
  }

  test_typedef_nonFunction_aliasElement_dynamic() async {
    var library = await buildLibrary(r'''
typedef A = dynamic;
void f(A a) {}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
      functions
        #F2 isComplete isOriginDeclaration isStatic f (nameOffset:26) (firstTokenOffset:21) (offset:26)
          element: <testLibrary>::@function::f
          formalParameters
            #F3 requiredPositional isOriginDeclaration a (nameOffset:30) (firstTokenOffset:28) (offset:30)
              element: <testLibrary>::@function::f::@formalParameter::a
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      aliasedType: dynamic
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F2
      formalParameters
        #E0 requiredPositional a
          firstFragment: #F3
          type: dynamic
            alias: <testLibrary>::@typeAlias::A
      returnType: void
''');
  }

  test_typedef_nonFunction_aliasElement_functionType() async {
    var library = await buildLibrary(r'''
typedef A1 = void Function();
typedef A2<R> = R Function();
void f1(A1 a) {}
void f2(A2<int> a) {}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A1 (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A1
        #F2 A2 (nameOffset:38) (firstTokenOffset:30) (offset:38)
          element: <testLibrary>::@typeAlias::A2
          typeParameters
            #F3 R (nameOffset:41) (firstTokenOffset:41) (offset:41)
              element: #E0 R
      functions
        #F4 isComplete isOriginDeclaration isStatic f1 (nameOffset:65) (firstTokenOffset:60) (offset:65)
          element: <testLibrary>::@function::f1
          formalParameters
            #F5 requiredPositional isOriginDeclaration a (nameOffset:71) (firstTokenOffset:68) (offset:71)
              element: <testLibrary>::@function::f1::@formalParameter::a
        #F6 isComplete isOriginDeclaration isStatic f2 (nameOffset:82) (firstTokenOffset:77) (offset:82)
          element: <testLibrary>::@function::f2
          formalParameters
            #F7 requiredPositional isOriginDeclaration a (nameOffset:93) (firstTokenOffset:85) (offset:93)
              element: <testLibrary>::@function::f2::@formalParameter::a
  typeAliases
    isSimplyBounded A1
      reference: <testLibrary>::@typeAlias::A1
      firstFragment: #F1
      aliasedType: void Function()
    isSimplyBounded A2
      reference: <testLibrary>::@typeAlias::A2
      firstFragment: #F2
      typeParameters
        #E0 R
          firstFragment: #F3
          variance: covariant
      aliasedType: R Function()
  functions
    isOriginDeclaration isStatic f1
      reference: <testLibrary>::@function::f1
      firstFragment: #F4
      formalParameters
        #E1 requiredPositional a
          firstFragment: #F5
          type: void Function()
            alias: <testLibrary>::@typeAlias::A1
      returnType: void
    isOriginDeclaration isStatic f2
      reference: <testLibrary>::@function::f2
      firstFragment: #F6
      formalParameters
        #E2 requiredPositional a
          firstFragment: #F7
          type: int Function()
            alias: <testLibrary>::@typeAlias::A2
              typeArguments
                int
      returnType: void
''');
  }

  test_typedef_nonFunction_aliasElement_interfaceType() async {
    var library = await buildLibrary(r'''
typedef A1 = List<int>;
typedef A2<T, U> = Map<T, U>;
void f1(A1 a) {}
void f2(A2<int, String> a) {}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A1 (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A1
        #F2 A2 (nameOffset:32) (firstTokenOffset:24) (offset:32)
          element: <testLibrary>::@typeAlias::A2
          typeParameters
            #F3 T (nameOffset:35) (firstTokenOffset:35) (offset:35)
              element: #E0 T
            #F4 U (nameOffset:38) (firstTokenOffset:38) (offset:38)
              element: #E1 U
      functions
        #F5 isComplete isOriginDeclaration isStatic f1 (nameOffset:59) (firstTokenOffset:54) (offset:59)
          element: <testLibrary>::@function::f1
          formalParameters
            #F6 requiredPositional isOriginDeclaration a (nameOffset:65) (firstTokenOffset:62) (offset:65)
              element: <testLibrary>::@function::f1::@formalParameter::a
        #F7 isComplete isOriginDeclaration isStatic f2 (nameOffset:76) (firstTokenOffset:71) (offset:76)
          element: <testLibrary>::@function::f2
          formalParameters
            #F8 requiredPositional isOriginDeclaration a (nameOffset:95) (firstTokenOffset:79) (offset:95)
              element: <testLibrary>::@function::f2::@formalParameter::a
  typeAliases
    isSimplyBounded A1
      reference: <testLibrary>::@typeAlias::A1
      firstFragment: #F1
      aliasedType: List<int>
    isSimplyBounded A2
      reference: <testLibrary>::@typeAlias::A2
      firstFragment: #F2
      typeParameters
        #E0 T
          firstFragment: #F3
          variance: covariant
        #E1 U
          firstFragment: #F4
          variance: covariant
      aliasedType: Map<T, U>
  functions
    isOriginDeclaration isStatic f1
      reference: <testLibrary>::@function::f1
      firstFragment: #F5
      formalParameters
        #E2 requiredPositional a
          firstFragment: #F6
          type: List<int>
            alias: <testLibrary>::@typeAlias::A1
      returnType: void
    isOriginDeclaration isStatic f2
      reference: <testLibrary>::@function::f2
      firstFragment: #F7
      formalParameters
        #E3 requiredPositional a
          firstFragment: #F8
          type: Map<int, String>
            alias: <testLibrary>::@typeAlias::A2
              typeArguments
                int
                String
      returnType: void
''');
  }

  test_typedef_nonFunction_aliasElement_never() async {
    var library = await buildLibrary(r'''
typedef A1 = Never;
typedef A2<T> = Never?;
void f1(A1 a) {}
void f2(A2<int> a) {}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A1 (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A1
        #F2 A2 (nameOffset:28) (firstTokenOffset:20) (offset:28)
          element: <testLibrary>::@typeAlias::A2
          typeParameters
            #F3 T (nameOffset:31) (firstTokenOffset:31) (offset:31)
              element: #E0 T
      functions
        #F4 isComplete isOriginDeclaration isStatic f1 (nameOffset:49) (firstTokenOffset:44) (offset:49)
          element: <testLibrary>::@function::f1
          formalParameters
            #F5 requiredPositional isOriginDeclaration a (nameOffset:55) (firstTokenOffset:52) (offset:55)
              element: <testLibrary>::@function::f1::@formalParameter::a
        #F6 isComplete isOriginDeclaration isStatic f2 (nameOffset:66) (firstTokenOffset:61) (offset:66)
          element: <testLibrary>::@function::f2
          formalParameters
            #F7 requiredPositional isOriginDeclaration a (nameOffset:77) (firstTokenOffset:69) (offset:77)
              element: <testLibrary>::@function::f2::@formalParameter::a
  typeAliases
    isSimplyBounded A1
      reference: <testLibrary>::@typeAlias::A1
      firstFragment: #F1
      aliasedType: Never
    isSimplyBounded A2
      reference: <testLibrary>::@typeAlias::A2
      firstFragment: #F2
      typeParameters
        #E0 T
          firstFragment: #F3
          variance: unrelated
      aliasedType: Never?
  functions
    isOriginDeclaration isStatic f1
      reference: <testLibrary>::@function::f1
      firstFragment: #F4
      formalParameters
        #E1 requiredPositional a
          firstFragment: #F5
          type: Never
            alias: <testLibrary>::@typeAlias::A1
      returnType: void
    isOriginDeclaration isStatic f2
      reference: <testLibrary>::@function::f2
      firstFragment: #F6
      formalParameters
        #E2 requiredPositional a
          firstFragment: #F7
          type: Never?
            alias: <testLibrary>::@typeAlias::A2
              typeArguments
                int
      returnType: void
''');
  }

  test_typedef_nonFunction_aliasElement_recordType_generic() async {
    var library = await buildLibrary(r'''
typedef A<T, U> = (T, U);
void f(A<int, String> a) {}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
            #F3 U (nameOffset:13) (firstTokenOffset:13) (offset:13)
              element: #E1 U
      functions
        #F4 isComplete isOriginDeclaration isStatic f (nameOffset:31) (firstTokenOffset:26) (offset:31)
          element: <testLibrary>::@function::f
          formalParameters
            #F5 requiredPositional isOriginDeclaration a (nameOffset:48) (firstTokenOffset:33) (offset:48)
              element: <testLibrary>::@function::f::@formalParameter::a
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: covariant
        #E1 U
          firstFragment: #F3
          variance: covariant
      aliasedType: (T, U)
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F4
      formalParameters
        #E2 requiredPositional a
          firstFragment: #F5
          type: (int, String)
            alias: <testLibrary>::@typeAlias::A
              typeArguments
                int
                String
      returnType: void
''');
  }

  test_typedef_nonFunction_aliasElement_typeParameterType() async {
    var library = await buildLibrary(r'''
typedef A<T> = T;
void f<U>(A<U> a) {}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
      functions
        #F3 isComplete isOriginDeclaration isStatic f (nameOffset:23) (firstTokenOffset:18) (offset:23)
          element: <testLibrary>::@function::f
          typeParameters
            #F4 U (nameOffset:25) (firstTokenOffset:25) (offset:25)
              element: #E1 U
          formalParameters
            #F5 requiredPositional isOriginDeclaration a (nameOffset:33) (firstTokenOffset:28) (offset:33)
              element: <testLibrary>::@function::f::@formalParameter::a
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: covariant
      aliasedType: T
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F3
      typeParameters
        #E1 U
          firstFragment: #F4
      formalParameters
        #E2 requiredPositional a
          firstFragment: #F5
          type: U
            alias: <testLibrary>::@typeAlias::A
              typeArguments
                U
      returnType: void
''');
  }

  test_typedef_nonFunction_aliasElement_void() async {
    var library = await buildLibrary(r'''
typedef A = void;
void f(A a) {}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
      functions
        #F2 isComplete isOriginDeclaration isStatic f (nameOffset:23) (firstTokenOffset:18) (offset:23)
          element: <testLibrary>::@function::f
          formalParameters
            #F3 requiredPositional isOriginDeclaration a (nameOffset:27) (firstTokenOffset:25) (offset:27)
              element: <testLibrary>::@function::f::@formalParameter::a
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      aliasedType: void
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F2
      formalParameters
        #E0 requiredPositional a
          firstFragment: #F3
          type: void
            alias: <testLibrary>::@typeAlias::A
      returnType: void
''');
  }

  test_typedef_nonFunction_asInterfaceType_interfaceType_none() async {
    var library = await buildLibrary(r'''
typedef X<T> = A<int, T>;

class A<T, U> {}

class B implements X<String> {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:33) (firstTokenOffset:27) (offset:33)
          element: <testLibrary>::@class::A
          typeParameters
            #F2 T (nameOffset:35) (firstTokenOffset:35) (offset:35)
              element: #E0 T
            #F3 U (nameOffset:38) (firstTokenOffset:38) (offset:38)
              element: #E1 U
          constructors
            #F4 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:33)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
        #F5 class B (nameOffset:51) (firstTokenOffset:45) (offset:51)
          element: <testLibrary>::@class::B
          constructors
            #F6 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:51)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
      typeAliases
        #F7 X (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::X
          typeParameters
            #F8 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E2 T
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
        #E1 U
          firstFragment: #F3
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F4
    isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F5
      interfaces
        A<int, String>
          alias: <testLibrary>::@typeAlias::X
            typeArguments
              String
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F6
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F7
      typeParameters
        #E2 T
          firstFragment: #F8
          variance: covariant
      aliasedType: A<int, T>
''');
  }

  test_typedef_nonFunction_asInterfaceType_interfaceType_question() async {
    var library = await buildLibrary(r'''
typedef X<T> = A<T>?;

class A<T> {}

class B {}

class C {}

class D implements B, X<int>, C {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:29) (firstTokenOffset:23) (offset:29)
          element: <testLibrary>::@class::A
          typeParameters
            #F2 T (nameOffset:31) (firstTokenOffset:31) (offset:31)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
        #F4 class B (nameOffset:44) (firstTokenOffset:38) (offset:44)
          element: <testLibrary>::@class::B
          constructors
            #F5 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:44)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
        #F6 class C (nameOffset:56) (firstTokenOffset:50) (offset:56)
          element: <testLibrary>::@class::C
          constructors
            #F7 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:56)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
        #F8 class D (nameOffset:68) (firstTokenOffset:62) (offset:68)
          element: <testLibrary>::@class::D
          constructors
            #F9 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:68)
              element: <testLibrary>::@class::D::@constructor::new
              typeName: D
      typeAliases
        #F10 X (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::X
          typeParameters
            #F11 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E1 T
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
    isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F4
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F5
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F6
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F7
    isSimplyBounded class D
      reference: <testLibrary>::@class::D
      firstFragment: #F8
      interfaces
        B
        C
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::D::@constructor::new
          firstFragment: #F9
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F10
      typeParameters
        #E1 T
          firstFragment: #F11
          variance: covariant
      aliasedType: A<T>?
''');
  }

  test_typedef_nonFunction_asInterfaceType_interfaceType_question2() async {
    var library = await buildLibrary(r'''
typedef X<T> = A<T?>;

class A<T> {}

class B {}

class C {}

class D implements B, X<int>, C {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:29) (firstTokenOffset:23) (offset:29)
          element: <testLibrary>::@class::A
          typeParameters
            #F2 T (nameOffset:31) (firstTokenOffset:31) (offset:31)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
        #F4 class B (nameOffset:44) (firstTokenOffset:38) (offset:44)
          element: <testLibrary>::@class::B
          constructors
            #F5 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:44)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
        #F6 class C (nameOffset:56) (firstTokenOffset:50) (offset:56)
          element: <testLibrary>::@class::C
          constructors
            #F7 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:56)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
        #F8 class D (nameOffset:68) (firstTokenOffset:62) (offset:68)
          element: <testLibrary>::@class::D
          constructors
            #F9 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:68)
              element: <testLibrary>::@class::D::@constructor::new
              typeName: D
      typeAliases
        #F10 X (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::X
          typeParameters
            #F11 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E1 T
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
    isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F4
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F5
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F6
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F7
    isSimplyBounded class D
      reference: <testLibrary>::@class::D
      firstFragment: #F8
      interfaces
        B
        A<int?>
          alias: <testLibrary>::@typeAlias::X
            typeArguments
              int
        C
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::D::@constructor::new
          firstFragment: #F9
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F10
      typeParameters
        #E1 T
          firstFragment: #F11
          variance: covariant
      aliasedType: A<T?>
''');
  }

  test_typedef_nonFunction_asInterfaceType_Never_none() async {
    var library = await buildLibrary(r'''
typedef X = Never;

class A implements X {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:26) (firstTokenOffset:20) (offset:26)
          element: <testLibrary>::@class::A
          constructors
            #F2 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:26)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
      typeAliases
        #F3 X (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::X
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F3
      aliasedType: Never
''');
  }

  test_typedef_nonFunction_asInterfaceType_Null_none() async {
    var library = await buildLibrary(r'''
typedef X = Null;

class A implements X {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:25) (firstTokenOffset:19) (offset:25)
          element: <testLibrary>::@class::A
          constructors
            #F2 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:25)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
      typeAliases
        #F3 X (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::X
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F3
      aliasedType: Null
''');
  }

  test_typedef_nonFunction_asInterfaceType_typeParameterType() async {
    var library = await buildLibrary(r'''
typedef X<T> = T;

class A {}

class B {}

class C<U> implements A, X<U>, B {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:25) (firstTokenOffset:19) (offset:25)
          element: <testLibrary>::@class::A
          constructors
            #F2 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:25)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
        #F3 class B (nameOffset:37) (firstTokenOffset:31) (offset:37)
          element: <testLibrary>::@class::B
          constructors
            #F4 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:37)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
        #F5 class C (nameOffset:49) (firstTokenOffset:43) (offset:49)
          element: <testLibrary>::@class::C
          typeParameters
            #F6 U (nameOffset:51) (firstTokenOffset:51) (offset:51)
              element: #E0 U
          constructors
            #F7 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:49)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
      typeAliases
        #F8 X (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::X
          typeParameters
            #F9 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E1 T
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
    isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F3
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F4
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F5
      typeParameters
        #E0 U
          firstFragment: #F6
      interfaces
        A
        B
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F7
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F8
      typeParameters
        #E1 T
          firstFragment: #F9
          variance: covariant
      aliasedType: T
''');
  }

  test_typedef_nonFunction_asInterfaceType_void() async {
    var library = await buildLibrary(r'''
typedef X = void;

class A {}

class B {}

class C implements A, X, B {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:25) (firstTokenOffset:19) (offset:25)
          element: <testLibrary>::@class::A
          constructors
            #F2 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:25)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
        #F3 class B (nameOffset:37) (firstTokenOffset:31) (offset:37)
          element: <testLibrary>::@class::B
          constructors
            #F4 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:37)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
        #F5 class C (nameOffset:49) (firstTokenOffset:43) (offset:49)
          element: <testLibrary>::@class::C
          constructors
            #F6 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:49)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
      typeAliases
        #F7 X (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::X
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
    isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F3
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F4
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F5
      interfaces
        A
        B
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F6
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F7
      aliasedType: void
''');
  }

  test_typedef_nonFunction_asMixinType_none() async {
    var library = await buildLibrary(r'''
typedef X = A<int>;

class A<T> {}

class B with X {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:27) (firstTokenOffset:21) (offset:27)
          element: <testLibrary>::@class::A
          typeParameters
            #F2 T (nameOffset:29) (firstTokenOffset:29) (offset:29)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:27)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
        #F4 class B (nameOffset:42) (firstTokenOffset:36) (offset:42)
          element: <testLibrary>::@class::B
          constructors
            #F5 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:42)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
      typeAliases
        #F6 X (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::X
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
    isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F4
      supertype: Object
      mixins
        A<int>
          alias: <testLibrary>::@typeAlias::X
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F5
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F6
      aliasedType: A<int>
''');
  }

  test_typedef_nonFunction_asMixinType_question() async {
    var library = await buildLibrary(r'''
typedef X = A<int>?;

class A<T> {}

mixin M1 {}

mixin M2 {}

class B with M1, X, M2 {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:28) (firstTokenOffset:22) (offset:28)
          element: <testLibrary>::@class::A
          typeParameters
            #F2 T (nameOffset:30) (firstTokenOffset:30) (offset:30)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:28)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
        #F4 class B (nameOffset:69) (firstTokenOffset:63) (offset:69)
          element: <testLibrary>::@class::B
          constructors
            #F5 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:69)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
      mixins
        #F6 mixin M1 (nameOffset:43) (firstTokenOffset:37) (offset:43)
          element: <testLibrary>::@mixin::M1
        #F7 mixin M2 (nameOffset:56) (firstTokenOffset:50) (offset:56)
          element: <testLibrary>::@mixin::M2
      typeAliases
        #F8 X (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::X
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
    isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F4
      supertype: Object
      mixins
        M1
        M2
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F5
  mixins
    isSimplyBounded mixin M1
      reference: <testLibrary>::@mixin::M1
      firstFragment: #F6
      superclassConstraints
        Object
    isSimplyBounded mixin M2
      reference: <testLibrary>::@mixin::M2
      firstFragment: #F7
      superclassConstraints
        Object
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F8
      aliasedType: A<int>?
''');
  }

  test_typedef_nonFunction_asMixinType_question2() async {
    var library = await buildLibrary(r'''
typedef X = A<int?>;

class A<T> {}

mixin M1 {}

mixin M2 {}

class B with M1, X, M2 {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:28) (firstTokenOffset:22) (offset:28)
          element: <testLibrary>::@class::A
          typeParameters
            #F2 T (nameOffset:30) (firstTokenOffset:30) (offset:30)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:28)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
        #F4 class B (nameOffset:69) (firstTokenOffset:63) (offset:69)
          element: <testLibrary>::@class::B
          constructors
            #F5 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:69)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
      mixins
        #F6 mixin M1 (nameOffset:43) (firstTokenOffset:37) (offset:43)
          element: <testLibrary>::@mixin::M1
        #F7 mixin M2 (nameOffset:56) (firstTokenOffset:50) (offset:56)
          element: <testLibrary>::@mixin::M2
      typeAliases
        #F8 X (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::X
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
    isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F4
      supertype: Object
      mixins
        M1
        A<int?>
          alias: <testLibrary>::@typeAlias::X
        M2
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F5
  mixins
    isSimplyBounded mixin M1
      reference: <testLibrary>::@mixin::M1
      firstFragment: #F6
      superclassConstraints
        Object
    isSimplyBounded mixin M2
      reference: <testLibrary>::@mixin::M2
      firstFragment: #F7
      superclassConstraints
        Object
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F8
      aliasedType: A<int?>
''');
  }

  test_typedef_nonFunction_asSuperType_interfaceType_Never_none() async {
    var library = await buildLibrary(r'''
typedef X = Never;

class A extends X {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 hasExtendsClause class A (nameOffset:26) (firstTokenOffset:20) (offset:26)
          element: <testLibrary>::@class::A
          constructors
            #F2 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:26)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
      typeAliases
        #F3 X (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::X
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F3
      aliasedType: Never
''');
  }

  test_typedef_nonFunction_asSuperType_interfaceType_none() async {
    var library = await buildLibrary(r'''
typedef X = A<int>;

class A<T> {}

class B extends X {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:27) (firstTokenOffset:21) (offset:27)
          element: <testLibrary>::@class::A
          typeParameters
            #F2 T (nameOffset:29) (firstTokenOffset:29) (offset:29)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:27)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
        #F4 hasExtendsClause class B (nameOffset:42) (firstTokenOffset:36) (offset:42)
          element: <testLibrary>::@class::B
          constructors
            #F5 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:42)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
      typeAliases
        #F6 X (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::X
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
    isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F4
      supertype: A<int>
        alias: <testLibrary>::@typeAlias::X
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F5
          superConstructor: SubstitutedConstructorElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::new
            substitution: {T: int}
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F6
      aliasedType: A<int>
''');
  }

  test_typedef_nonFunction_asSuperType_interfaceType_none_viaTypeParameter() async {
    var library = await buildLibrary(r'''
typedef X<T> = T;

class A<T> {}

class B extends X<A<int>> {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:25) (firstTokenOffset:19) (offset:25)
          element: <testLibrary>::@class::A
          typeParameters
            #F2 T (nameOffset:27) (firstTokenOffset:27) (offset:27)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:25)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
        #F4 hasExtendsClause class B (nameOffset:40) (firstTokenOffset:34) (offset:40)
          element: <testLibrary>::@class::B
          constructors
            #F5 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:40)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
      typeAliases
        #F6 X (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::X
          typeParameters
            #F7 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E1 T
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
    isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F4
      supertype: A<int>
        alias: <testLibrary>::@typeAlias::X
          typeArguments
            A<int>
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F5
          superConstructor: SubstitutedConstructorElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::new
            substitution: {T: int}
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F6
      typeParameters
        #E1 T
          firstFragment: #F7
          variance: covariant
      aliasedType: T
''');
  }

  test_typedef_nonFunction_asSuperType_interfaceType_Null_none() async {
    var library = await buildLibrary(r'''
typedef X = Null;

class A extends X {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 hasExtendsClause class A (nameOffset:25) (firstTokenOffset:19) (offset:25)
          element: <testLibrary>::@class::A
          constructors
            #F2 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:25)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
      typeAliases
        #F3 X (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::X
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F3
      aliasedType: Null
''');
  }

  test_typedef_nonFunction_asSuperType_interfaceType_question() async {
    var library = await buildLibrary(r'''
typedef X = A<int>?;

class A<T> {}

class D extends X {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:28) (firstTokenOffset:22) (offset:28)
          element: <testLibrary>::@class::A
          typeParameters
            #F2 T (nameOffset:30) (firstTokenOffset:30) (offset:30)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:28)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
        #F4 hasExtendsClause class D (nameOffset:43) (firstTokenOffset:37) (offset:43)
          element: <testLibrary>::@class::D
          constructors
            #F5 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:43)
              element: <testLibrary>::@class::D::@constructor::new
              typeName: D
      typeAliases
        #F6 X (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::X
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
    isSimplyBounded class D
      reference: <testLibrary>::@class::D
      firstFragment: #F4
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::D::@constructor::new
          firstFragment: #F5
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F6
      aliasedType: A<int>?
''');
  }

  test_typedef_nonFunction_asSuperType_interfaceType_question2() async {
    var library = await buildLibrary(r'''
typedef X = A<int?>;

class A<T> {}

class D extends X {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:28) (firstTokenOffset:22) (offset:28)
          element: <testLibrary>::@class::A
          typeParameters
            #F2 T (nameOffset:30) (firstTokenOffset:30) (offset:30)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:28)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
        #F4 hasExtendsClause class D (nameOffset:43) (firstTokenOffset:37) (offset:43)
          element: <testLibrary>::@class::D
          constructors
            #F5 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:43)
              element: <testLibrary>::@class::D::@constructor::new
              typeName: D
      typeAliases
        #F6 X (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::X
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
    isSimplyBounded class D
      reference: <testLibrary>::@class::D
      firstFragment: #F4
      supertype: A<int?>
        alias: <testLibrary>::@typeAlias::X
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::D::@constructor::new
          firstFragment: #F5
          superConstructor: SubstitutedConstructorElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::new
            substitution: {T: int?}
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F6
      aliasedType: A<int?>
''');
  }

  test_typedef_nonFunction_asSuperType_Never_none() async {
    var library = await buildLibrary(r'''
typedef X = Never;

class A extends X {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 hasExtendsClause class A (nameOffset:26) (firstTokenOffset:20) (offset:26)
          element: <testLibrary>::@class::A
          constructors
            #F2 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:26)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
      typeAliases
        #F3 X (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::X
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F3
      aliasedType: Never
''');
  }

  test_typedef_nonFunction_asSuperType_Null_none() async {
    var library = await buildLibrary(r'''
typedef X = Null;

class A extends X {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 hasExtendsClause class A (nameOffset:25) (firstTokenOffset:19) (offset:25)
          element: <testLibrary>::@class::A
          constructors
            #F2 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:25)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
      typeAliases
        #F3 X (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::X
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F3
      aliasedType: Null
''');
  }

  test_typedef_nonFunction_missingName() async {
    var library = await buildLibrary(r'''
typedef = int;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 <null-name> (nameOffset:<null>) (firstTokenOffset:0) (offset:0)
          element: <testLibrary>::@typeAlias::#0
  typeAliases
    isSimplyBounded <null-name>
      reference: <testLibrary>::@typeAlias::#0
      firstFragment: #F1
      aliasedType: int
''');
  }

  test_typedef_nonFunction_using_dynamic() async {
    var library = await buildLibrary(r'''
typedef A = dynamic;
void f(A a) {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
      functions
        #F2 isComplete isOriginDeclaration isStatic f (nameOffset:26) (firstTokenOffset:21) (offset:26)
          element: <testLibrary>::@function::f
          formalParameters
            #F3 requiredPositional isOriginDeclaration a (nameOffset:30) (firstTokenOffset:28) (offset:30)
              element: <testLibrary>::@function::f::@formalParameter::a
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      aliasedType: dynamic
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F2
      formalParameters
        #E0 requiredPositional a
          firstFragment: #F3
          type: dynamic
            alias: <testLibrary>::@typeAlias::A
      returnType: void
''');
  }

  test_typedef_nonFunction_using_interface_disabled() async {
    var library = await buildLibrary(r'''
// %before-language-feature: nonfunction-type-aliases
typedef A = int;
void f(A a) {}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:24) (firstTokenOffset:16) (offset:24)
          element: <testLibrary>::@typeAlias::A
      functions
        #F2 isComplete isOriginDeclaration isStatic f (nameOffset:38) (firstTokenOffset:33) (offset:38)
          element: <testLibrary>::@function::f
          formalParameters
            #F3 requiredPositional isOriginDeclaration a (nameOffset:42) (firstTokenOffset:40) (offset:42)
              element: <testLibrary>::@function::f::@formalParameter::a
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      aliasedType: dynamic Function()
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F2
      formalParameters
        #E0 requiredPositional a
          firstFragment: #F3
          type: dynamic Function()
            alias: <testLibrary>::@typeAlias::A
      returnType: void
''');
  }

  test_typedef_nonFunction_using_interface_noTypeParameters() async {
    var library = await buildLibrary(r'''
typedef A = int;
void f(A a) {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
      functions
        #F2 isComplete isOriginDeclaration isStatic f (nameOffset:22) (firstTokenOffset:17) (offset:22)
          element: <testLibrary>::@function::f
          formalParameters
            #F3 requiredPositional isOriginDeclaration a (nameOffset:26) (firstTokenOffset:24) (offset:26)
              element: <testLibrary>::@function::f::@formalParameter::a
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      aliasedType: int
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F2
      formalParameters
        #E0 requiredPositional a
          firstFragment: #F3
          type: int
            alias: <testLibrary>::@typeAlias::A
      returnType: void
''');
  }

  test_typedef_nonFunction_using_interface_noTypeParameters_question() async {
    var library = await buildLibrary(r'''
typedef A = int?;
void f(A a) {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
      functions
        #F2 isComplete isOriginDeclaration isStatic f (nameOffset:23) (firstTokenOffset:18) (offset:23)
          element: <testLibrary>::@function::f
          formalParameters
            #F3 requiredPositional isOriginDeclaration a (nameOffset:27) (firstTokenOffset:25) (offset:27)
              element: <testLibrary>::@function::f::@formalParameter::a
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      aliasedType: int?
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F2
      formalParameters
        #E0 requiredPositional a
          firstFragment: #F3
          type: int?
            alias: <testLibrary>::@typeAlias::A
      returnType: void
''');
  }

  test_typedef_nonFunction_using_interface_withTypeParameters() async {
    var library = await buildLibrary(r'''
typedef A<T> = Map<int, T>;
void f(A<String> a) {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
      functions
        #F3 isComplete isOriginDeclaration isStatic f (nameOffset:33) (firstTokenOffset:28) (offset:33)
          element: <testLibrary>::@function::f
          formalParameters
            #F4 requiredPositional isOriginDeclaration a (nameOffset:45) (firstTokenOffset:35) (offset:45)
              element: <testLibrary>::@function::f::@formalParameter::a
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: covariant
      aliasedType: Map<int, T>
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F3
      formalParameters
        #E1 requiredPositional a
          firstFragment: #F4
          type: Map<int, String>
            alias: <testLibrary>::@typeAlias::A
              typeArguments
                String
      returnType: void
''');
  }

  test_typedef_nonFunction_using_Never_none() async {
    var library = await buildLibrary(r'''
typedef A = Never;
void f(A a) {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
      functions
        #F2 isComplete isOriginDeclaration isStatic f (nameOffset:24) (firstTokenOffset:19) (offset:24)
          element: <testLibrary>::@function::f
          formalParameters
            #F3 requiredPositional isOriginDeclaration a (nameOffset:28) (firstTokenOffset:26) (offset:28)
              element: <testLibrary>::@function::f::@formalParameter::a
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      aliasedType: Never
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F2
      formalParameters
        #E0 requiredPositional a
          firstFragment: #F3
          type: Never
            alias: <testLibrary>::@typeAlias::A
      returnType: void
''');
  }

  test_typedef_nonFunction_using_Never_question() async {
    var library = await buildLibrary(r'''
typedef A = Never?;
void f(A a) {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
      functions
        #F2 isComplete isOriginDeclaration isStatic f (nameOffset:25) (firstTokenOffset:20) (offset:25)
          element: <testLibrary>::@function::f
          formalParameters
            #F3 requiredPositional isOriginDeclaration a (nameOffset:29) (firstTokenOffset:27) (offset:29)
              element: <testLibrary>::@function::f::@formalParameter::a
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      aliasedType: Never?
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F2
      formalParameters
        #E0 requiredPositional a
          firstFragment: #F3
          type: Never?
            alias: <testLibrary>::@typeAlias::A
      returnType: void
''');
  }

  test_typedef_nonFunction_using_notGeneric_nullability() async {
    var library = await buildLibrary(r'''
typedef A1 = String;
typedef A2 = String?;
void f1(A1 a) {}
void f2(A1? a) {}
void f3(A2 a) {}
void f4(A2? a) {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A1 (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A1
        #F2 A2 (nameOffset:29) (firstTokenOffset:21) (offset:29)
          element: <testLibrary>::@typeAlias::A2
      functions
        #F3 isComplete isOriginDeclaration isStatic f1 (nameOffset:48) (firstTokenOffset:43) (offset:48)
          element: <testLibrary>::@function::f1
          formalParameters
            #F4 requiredPositional isOriginDeclaration a (nameOffset:54) (firstTokenOffset:51) (offset:54)
              element: <testLibrary>::@function::f1::@formalParameter::a
        #F5 isComplete isOriginDeclaration isStatic f2 (nameOffset:65) (firstTokenOffset:60) (offset:65)
          element: <testLibrary>::@function::f2
          formalParameters
            #F6 requiredPositional isOriginDeclaration a (nameOffset:72) (firstTokenOffset:68) (offset:72)
              element: <testLibrary>::@function::f2::@formalParameter::a
        #F7 isComplete isOriginDeclaration isStatic f3 (nameOffset:83) (firstTokenOffset:78) (offset:83)
          element: <testLibrary>::@function::f3
          formalParameters
            #F8 requiredPositional isOriginDeclaration a (nameOffset:89) (firstTokenOffset:86) (offset:89)
              element: <testLibrary>::@function::f3::@formalParameter::a
        #F9 isComplete isOriginDeclaration isStatic f4 (nameOffset:100) (firstTokenOffset:95) (offset:100)
          element: <testLibrary>::@function::f4
          formalParameters
            #F10 requiredPositional isOriginDeclaration a (nameOffset:107) (firstTokenOffset:103) (offset:107)
              element: <testLibrary>::@function::f4::@formalParameter::a
  typeAliases
    isSimplyBounded A1
      reference: <testLibrary>::@typeAlias::A1
      firstFragment: #F1
      aliasedType: String
    isSimplyBounded A2
      reference: <testLibrary>::@typeAlias::A2
      firstFragment: #F2
      aliasedType: String?
  functions
    isOriginDeclaration isStatic f1
      reference: <testLibrary>::@function::f1
      firstFragment: #F3
      formalParameters
        #E0 requiredPositional a
          firstFragment: #F4
          type: String
            alias: <testLibrary>::@typeAlias::A1
      returnType: void
    isOriginDeclaration isStatic f2
      reference: <testLibrary>::@function::f2
      firstFragment: #F5
      formalParameters
        #E1 requiredPositional a
          firstFragment: #F6
          type: String?
            alias: <testLibrary>::@typeAlias::A1
              nullabilitySuffix: NullabilitySuffix.question
      returnType: void
    isOriginDeclaration isStatic f3
      reference: <testLibrary>::@function::f3
      firstFragment: #F7
      formalParameters
        #E2 requiredPositional a
          firstFragment: #F8
          type: String?
            alias: <testLibrary>::@typeAlias::A2
      returnType: void
    isOriginDeclaration isStatic f4
      reference: <testLibrary>::@function::f4
      firstFragment: #F9
      formalParameters
        #E3 requiredPositional a
          firstFragment: #F10
          type: String?
            alias: <testLibrary>::@typeAlias::A2
              nullabilitySuffix: NullabilitySuffix.question
      returnType: void
''');
  }

  test_typedef_nonFunction_using_typeParameter_none() async {
    var library = await buildLibrary(r'''
typedef A<T> = T;
void f1(A a) {}
void f2(A<int> a) {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
      functions
        #F3 isComplete isOriginDeclaration isStatic f1 (nameOffset:23) (firstTokenOffset:18) (offset:23)
          element: <testLibrary>::@function::f1
          formalParameters
            #F4 requiredPositional isOriginDeclaration a (nameOffset:28) (firstTokenOffset:26) (offset:28)
              element: <testLibrary>::@function::f1::@formalParameter::a
        #F5 isComplete isOriginDeclaration isStatic f2 (nameOffset:39) (firstTokenOffset:34) (offset:39)
          element: <testLibrary>::@function::f2
          formalParameters
            #F6 requiredPositional isOriginDeclaration a (nameOffset:49) (firstTokenOffset:42) (offset:49)
              element: <testLibrary>::@function::f2::@formalParameter::a
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: covariant
      aliasedType: T
  functions
    isOriginDeclaration isStatic f1
      reference: <testLibrary>::@function::f1
      firstFragment: #F3
      formalParameters
        #E1 requiredPositional a
          firstFragment: #F4
          type: dynamic
            alias: <testLibrary>::@typeAlias::A
              typeArguments
                dynamic
      returnType: void
    isOriginDeclaration isStatic f2
      reference: <testLibrary>::@function::f2
      firstFragment: #F5
      formalParameters
        #E2 requiredPositional a
          firstFragment: #F6
          type: int
            alias: <testLibrary>::@typeAlias::A
              typeArguments
                int
      returnType: void
''');
  }

  test_typedef_nonFunction_using_typeParameter_question() async {
    var library = await buildLibrary(r'''
typedef A<T> = T?;
void f1(A a) {}
void f2(A<int> a) {}
void f3(A<int>? a) {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
          typeParameters
            #F2 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E0 T
      functions
        #F3 isComplete isOriginDeclaration isStatic f1 (nameOffset:24) (firstTokenOffset:19) (offset:24)
          element: <testLibrary>::@function::f1
          formalParameters
            #F4 requiredPositional isOriginDeclaration a (nameOffset:29) (firstTokenOffset:27) (offset:29)
              element: <testLibrary>::@function::f1::@formalParameter::a
        #F5 isComplete isOriginDeclaration isStatic f2 (nameOffset:40) (firstTokenOffset:35) (offset:40)
          element: <testLibrary>::@function::f2
          formalParameters
            #F6 requiredPositional isOriginDeclaration a (nameOffset:50) (firstTokenOffset:43) (offset:50)
              element: <testLibrary>::@function::f2::@formalParameter::a
        #F7 isComplete isOriginDeclaration isStatic f3 (nameOffset:61) (firstTokenOffset:56) (offset:61)
          element: <testLibrary>::@function::f3
          formalParameters
            #F8 requiredPositional isOriginDeclaration a (nameOffset:72) (firstTokenOffset:64) (offset:72)
              element: <testLibrary>::@function::f3::@formalParameter::a
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          variance: covariant
      aliasedType: T?
  functions
    isOriginDeclaration isStatic f1
      reference: <testLibrary>::@function::f1
      firstFragment: #F3
      formalParameters
        #E1 requiredPositional a
          firstFragment: #F4
          type: dynamic
            alias: <testLibrary>::@typeAlias::A
              typeArguments
                dynamic
      returnType: void
    isOriginDeclaration isStatic f2
      reference: <testLibrary>::@function::f2
      firstFragment: #F5
      formalParameters
        #E2 requiredPositional a
          firstFragment: #F6
          type: int?
            alias: <testLibrary>::@typeAlias::A
              typeArguments
                int
      returnType: void
    isOriginDeclaration isStatic f3
      reference: <testLibrary>::@function::f3
      firstFragment: #F7
      formalParameters
        #E3 requiredPositional a
          firstFragment: #F8
          type: int?
            alias: <testLibrary>::@typeAlias::A
              typeArguments
                int
              nullabilitySuffix: NullabilitySuffix.question
      returnType: void
''');
  }

  test_typedef_nonFunction_using_void() async {
    var library = await buildLibrary(r'''
typedef A = void;
void f(A a) {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
      functions
        #F2 isComplete isOriginDeclaration isStatic f (nameOffset:23) (firstTokenOffset:18) (offset:23)
          element: <testLibrary>::@function::f
          formalParameters
            #F3 requiredPositional isOriginDeclaration a (nameOffset:27) (firstTokenOffset:25) (offset:27)
              element: <testLibrary>::@function::f::@formalParameter::a
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      aliasedType: void
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F2
      formalParameters
        #E0 requiredPositional a
          firstFragment: #F3
          type: void
            alias: <testLibrary>::@typeAlias::A
      returnType: void
''');
  }

  test_typedef_selfReference_recordType() async {
    var library = await buildLibrary(r'''
typedef F = (F, int) Function();
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      typeAliases
        #F1 F (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::F
  typeAliases
    hasSelfReference F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      aliasedType: (dynamic, int) Function()
''');
  }

  test_typedefs() async {
    var library = await buildLibrary(r'''
f() {}
g() {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      functions
        #F1 hasImplicitReturnType isComplete isOriginDeclaration isStatic f (nameOffset:0) (firstTokenOffset:0) (offset:0)
          element: <testLibrary>::@function::f
        #F2 hasImplicitReturnType isComplete isOriginDeclaration isStatic g (nameOffset:7) (firstTokenOffset:7) (offset:7)
          element: <testLibrary>::@function::g
  functions
    hasImplicitReturnType isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F1
      returnType: dynamic
    hasImplicitReturnType isOriginDeclaration isStatic g
      reference: <testLibrary>::@function::g
      firstFragment: #F2
      returnType: dynamic
''');
  }
}

@reflectiveTest
class TypeAliasElementTest_fromBytes extends TypeAliasElementTest {
  @override
  bool get keepLinkingLibraries => false;
}

@reflectiveTest
class TypeAliasElementTest_keepLinking extends TypeAliasElementTest {
  @override
  bool get keepLinkingLibraries => true;
}
