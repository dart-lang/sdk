// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test/expect.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../dart/resolution/node_text_expectations.dart';
import '../elements_base.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ExtensionElementTest_keepLinking);
    defineReflectiveTests(ExtensionElementTest_fromBytes);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

abstract class ExtensionElementTest extends ElementsBaseTest {
  test_constructor_factoryHead_named() async {
    var library = await buildLibrary(r'''
class A {
  A();
}
extension E on A {
  factory named() => throw 0;
}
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
            #F2 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:12)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 12
      extensions
        #F3 extension E (nameOffset:29) (firstTokenOffset:19) (offset:29)
          element: <testLibrary>::@extension::E
          constructors
            #F4 isComplete isFactory isOriginDeclaration named (nameOffset:48) (firstTokenOffset:40) (offset:48)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 40
              typeName: null
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F3
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
      constructors
        isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F4
          returnType: A
''');
  }

  test_constructor_factoryHead_named_beforeStaticExtensions() async {
    var library = await buildLibrary(r'''
// %before-language-feature: static-extensions
class A {
  A();
}
extension E on A {
  factory named() => throw 0;
}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:22) (firstTokenOffset:16) (offset:22)
          element: <testLibrary>::@class::A
          constructors
            #F2 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:28) (offset:28)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 28
      extensions
        #F3 extension E (nameOffset:45) (firstTokenOffset:35) (offset:45)
          element: <testLibrary>::@extension::E
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F3
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
''');
  }

  test_constructor_factoryHead_named_const_body() async {
    var library = await buildLibrary(r'''
class A {
  A();
}
extension E on A {
  const factory named() => throw 0;
}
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
            #F2 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:12)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 12
      extensions
        #F3 extension E (nameOffset:29) (firstTokenOffset:19) (offset:29)
          element: <testLibrary>::@extension::E
          constructors
            #F4 isComplete isConst isFactory isOriginDeclaration named (nameOffset:54) (firstTokenOffset:40) (offset:54)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 46
              typeName: null
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F3
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
      constructors
        isConst isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F4
          returnType: A
''');
  }

  test_constructor_factoryHead_named_const_external() async {
    var library = await buildLibrary(r'''
class A {
  A();
}
extension E on A {
  external const factory named();
}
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
            #F2 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:12)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 12
      extensions
        #F3 extension E (nameOffset:29) (firstTokenOffset:19) (offset:29)
          element: <testLibrary>::@extension::E
          constructors
            #F4 isComplete isConst isExternal isFactory isOriginDeclaration named (nameOffset:63) (firstTokenOffset:40) (offset:63)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 55
              typeName: null
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F3
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
      constructors
        isConst isExternal isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F4
          returnType: A
''');
  }

  test_constructor_factoryHead_named_const_noBody() async {
    var library = await buildLibrary(r'''
class A {
  A();
}
extension E on A {
  const factory named();
}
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
            #F2 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:12)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 12
      extensions
        #F3 extension E (nameOffset:29) (firstTokenOffset:19) (offset:29)
          element: <testLibrary>::@extension::E
          constructors
            #F4 isConst isFactory isOriginDeclaration named (nameOffset:54) (firstTokenOffset:40) (offset:54)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 46
              typeName: null
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F3
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
      constructors
        isConst isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F4
          returnType: A
''');
  }

  test_constructor_factoryHead_named_const_redirecting() async {
    var library = await buildLibrary(r'''
class A {
  A();
}
extension E on A {
  const factory named() = A;
}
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
            #F2 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:12)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 12
      extensions
        #F3 extension E (nameOffset:29) (firstTokenOffset:19) (offset:29)
          element: <testLibrary>::@extension::E
          constructors
            #F4 isComplete isConst isFactory isOriginDeclaration isRedirecting named (nameOffset:54) (firstTokenOffset:40) (offset:54)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 46
              typeName: null
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F3
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
      constructors
        isConst isFactory isOriginDeclaration isRedirecting named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F4
          returnType: A
          redirectedConstructor: <testLibrary>::@class::A::@constructor::new
''');
  }

  test_constructor_factoryHead_named_defaultValue() async {
    var library = await buildLibrary(r'''
const c = 0;

class A {
  A();
}

extension E on A {
  factory named([int a = c]) => throw 0;
}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:20) (firstTokenOffset:14) (offset:20)
          element: <testLibrary>::@class::A
          constructors
            #F2 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:26) (offset:26)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 26
      extensions
        #F3 extension E (nameOffset:44) (firstTokenOffset:34) (offset:44)
          element: <testLibrary>::@extension::E
          constructors
            #F4 isComplete isFactory isOriginDeclaration named (nameOffset:63) (firstTokenOffset:55) (offset:63)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 55
              typeName: null
              formalParameters
                #F5 optionalPositional isOriginDeclaration a (nameOffset:74) (firstTokenOffset:70) (offset:74)
                  element: <testLibrary>::@extension::E::@constructor::named::@formalParameter::a
                  constantInitializer2: expression_0
                    UnqualifiedNameExpression
                      name: c @78
                      resolution: GetterInvocationResolution
                        element: <testLibrary>::@getter::c
                        type: int
                      staticType: int
                  constantInitializer: expression_1
                    SimpleIdentifier
                      token: c @78
                      element: <testLibrary>::@getter::c
                      staticType: int
      topLevelVariables
        #F6 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic c (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::c
          constantInitializer2: expression_2
            IntegerLiteral
              literal: 0 @10
              staticType: int
          inducedGetter: #F7
      getters
        #F7 isComplete isOriginVariable isStatic c (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::c
          inducingVariable: #F6
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F3
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
      constructors
        isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F4
          formalParameters
            #E0 optionalPositional hasDefaultValue a
              firstFragment: #F5
              type: int
              constantInitializer2: expression_0
              constantInitializer: expression_1
          returnType: A
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer c
      reference: <testLibrary>::@topLevelVariable::c
      firstFragment: #F6
      type: int
      constantInitializer2: expression_2
      getter: <testLibrary>::@getter::c
  getters
    isOriginVariable isStatic c
      reference: <testLibrary>::@getter::c
      firstFragment: #F7
      returnType: int
      variable: <testLibrary>::@topLevelVariable::c
''');
  }

  test_constructor_factoryHead_named_external() async {
    var library = await buildLibrary(r'''
class A {
  A();
}
extension E on A {
  external factory named();
}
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
            #F2 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:12)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 12
      extensions
        #F3 extension E (nameOffset:29) (firstTokenOffset:19) (offset:29)
          element: <testLibrary>::@extension::E
          constructors
            #F4 isComplete isExternal isFactory isOriginDeclaration named (nameOffset:57) (firstTokenOffset:40) (offset:57)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 49
              typeName: null
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F3
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
      constructors
        isExternal isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F4
          returnType: A
''');
  }

  test_constructor_factoryHead_named_genericExtension() async {
    var library = await buildLibrary(r'''
extension E<T> on List<T> {
  factory named() => throw 0;
}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
          typeParameters
            #F2 T (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: #E0 T
          constructors
            #F3 isComplete isFactory isOriginDeclaration named (nameOffset:38) (firstTokenOffset:30) (offset:38)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 30
              typeName: null
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      extendedType: List<T>
      onDeclaration: dart:core::@class::List
      constructors
        hasEnclosingTypeParameterReference isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F3
          returnType: List<T>
''');
  }

  test_constructor_factoryHead_named_genericExtension_typeParameterNotUsed() async {
    var library = await buildLibrary(r'''
class A {}

extension E<T> on A {
  factory named() => throw 0;
}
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
      extensions
        #F3 extension E (nameOffset:22) (firstTokenOffset:12) (offset:22)
          element: <testLibrary>::@extension::E
          typeParameters
            #F4 T (nameOffset:24) (firstTokenOffset:24) (offset:24)
              element: #E0 T
          constructors
            #F5 isComplete isFactory isOriginDeclaration named (nameOffset:44) (firstTokenOffset:36) (offset:44)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 36
              typeName: null
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F3
      typeParameters
        #E0 T
          firstFragment: #F4
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
      constructors
        isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F5
          returnType: A
''');
  }

  test_constructor_factoryHead_named_noBody() async {
    var library = await buildLibrary(r'''
class A {
  A();
}
extension E on A {
  factory named();
}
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
            #F2 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:12)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 12
      extensions
        #F3 extension E (nameOffset:29) (firstTokenOffset:19) (offset:29)
          element: <testLibrary>::@extension::E
          constructors
            #F4 isFactory isOriginDeclaration named (nameOffset:48) (firstTokenOffset:40) (offset:48)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 40
              typeName: null
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F3
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
      constructors
        isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F4
          returnType: A
''');
  }

  test_constructor_factoryHead_named_noOnDeclaration() async {
    var library = await buildLibrary(r'''
extension E on int? {
  factory named() => throw 0;
}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
          constructors
            #F2 isComplete isFactory isOriginDeclaration named (nameOffset:32) (firstTokenOffset:24) (offset:32)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 24
              typeName: null
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: int?
      onDeclaration: <null>
      constructors
        isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F2
          returnType: InvalidType
''');
  }

  test_constructor_factoryHead_named_redirecting() async {
    var library = await buildLibrary(r'''
class A {
  A();
}
extension E on A {
  factory named() = A;
}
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
            #F2 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:12)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 12
      extensions
        #F3 extension E (nameOffset:29) (firstTokenOffset:19) (offset:29)
          element: <testLibrary>::@extension::E
          constructors
            #F4 isComplete isFactory isOriginDeclaration isRedirecting named (nameOffset:48) (firstTokenOffset:40) (offset:48)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 40
              typeName: null
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F3
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
      constructors
        isFactory isOriginDeclaration isRedirecting named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F4
          returnType: A
          redirectedConstructor: <testLibrary>::@class::A::@constructor::new
''');
  }

  test_constructor_factoryHead_named_redirecting_formalParameterSameAsClass() async {
    var library = await buildLibrary(r'''
class A {
  A(int x);
}

extension E on A {
  factory named(int A) = A;
}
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
            #F2 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:12)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 12
              formalParameters
                #F3 requiredPositional isOriginDeclaration x (nameOffset:18) (firstTokenOffset:14) (offset:18)
                  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::x
      extensions
        #F4 extension E (nameOffset:35) (firstTokenOffset:25) (offset:35)
          element: <testLibrary>::@extension::E
          constructors
            #F5 isComplete isFactory isOriginDeclaration isRedirecting named (nameOffset:54) (firstTokenOffset:46) (offset:54)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 46
              typeName: null
              formalParameters
                #F6 requiredPositional isOriginDeclaration A (nameOffset:64) (firstTokenOffset:60) (offset:64)
                  element: <testLibrary>::@extension::E::@constructor::named::@formalParameter::A
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
          formalParameters
            #E0 requiredPositional x
              firstFragment: #F3
              type: int
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F4
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
      constructors
        isFactory isOriginDeclaration isRedirecting named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F5
          formalParameters
            #E1 requiredPositional A
              firstFragment: #F6
              type: int
          returnType: A
          redirectedConstructor: <testLibrary>::@class::A::@constructor::new
''');
  }

  test_constructor_factoryHead_named_redirecting_generic() async {
    var library = await buildLibrary(r'''
class A<T> {
  A();
}

extension E on A<int> {
  factory named() = A;
}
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
          typeParameters
            #F2 T (nameOffset:8) (firstTokenOffset:8) (offset:8)
              element: #E0 T
          constructors
            #F3 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:15) (offset:15)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 15
      extensions
        #F4 extension E (nameOffset:33) (firstTokenOffset:23) (offset:33)
          element: <testLibrary>::@extension::E
          constructors
            #F5 isComplete isFactory isOriginDeclaration isRedirecting named (nameOffset:57) (firstTokenOffset:49) (offset:57)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 49
              typeName: null
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F4
      extendedType: A<int>
      onDeclaration: <testLibrary>::@class::A
      constructors
        isFactory isOriginDeclaration isRedirecting named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F5
          returnType: A<int>
          redirectedConstructor: SubstitutedConstructorElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::new
            substitution: {T: int}
''');
  }

  test_constructor_factoryHead_named_unnamedExtension() async {
    var library = await buildLibrary(r'''
class A {
  A();
}
extension on A {
  factory named() => throw 0;
}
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
            #F2 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:12)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 12
      extensions
        #F3 extension <null-name> (nameOffset:<null>) (firstTokenOffset:19) (offset:19)
          element: <testLibrary>::@extension::#0
          constructors
            #F4 isComplete isFactory isOriginDeclaration named (nameOffset:46) (firstTokenOffset:38) (offset:46)
              element: <testLibrary>::@extension::#0::@constructor::named
              factoryKeywordOffset: 38
              typeName: null
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension <null-name>
      reference: <testLibrary>::@extension::#0
      firstFragment: #F3
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
      constructors
        isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::#0::@constructor::named
          firstFragment: #F4
          returnType: A
''');
  }

  test_constructor_factoryHead_redirecting_extensionName() async {
    var library = await buildLibrary(r'''
class A<T> {}

extension E<V> on A<V> {
  factory redirected() = E.named;
  factory named() => throw 0;
}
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
          typeParameters
            #F2 T (nameOffset:8) (firstTokenOffset:8) (offset:8)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
      extensions
        #F4 extension E (nameOffset:25) (firstTokenOffset:15) (offset:25)
          element: <testLibrary>::@extension::E
          typeParameters
            #F5 V (nameOffset:27) (firstTokenOffset:27) (offset:27)
              element: #E1 V
          constructors
            #F6 isComplete isFactory isOriginDeclaration isRedirecting redirected (nameOffset:50) (firstTokenOffset:42) (offset:50)
              element: <testLibrary>::@extension::E::@constructor::redirected
              factoryKeywordOffset: 42
              typeName: null
            #F7 isComplete isFactory isOriginDeclaration named (nameOffset:84) (firstTokenOffset:76) (offset:84)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 76
              typeName: null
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
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F4
      typeParameters
        #E1 V
          firstFragment: #F5
      extendedType: A<V>
      onDeclaration: <testLibrary>::@class::A
      constructors
        hasEnclosingTypeParameterReference isFactory isOriginDeclaration isRedirecting redirected
          reference: <testLibrary>::@extension::E::@constructor::redirected
          firstFragment: #F6
          returnType: A<V>
          redirectedConstructor: SubstitutedConstructorElementImpl
            baseElement: <testLibrary>::@extension::E::@constructor::named
            substitution: {V: V}
        hasEnclosingTypeParameterReference isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F7
          returnType: A<V>
''');
  }

  test_constructor_factoryHead_redirecting_onDeclaration() async {
    var library = await buildLibrary(r'''
class A<T> {}

extension E<V> on A<V> {
  factory redirected() = A.named;
  factory named() => throw 0;
}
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
          typeParameters
            #F2 T (nameOffset:8) (firstTokenOffset:8) (offset:8)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
      extensions
        #F4 extension E (nameOffset:25) (firstTokenOffset:15) (offset:25)
          element: <testLibrary>::@extension::E
          typeParameters
            #F5 V (nameOffset:27) (firstTokenOffset:27) (offset:27)
              element: #E1 V
          constructors
            #F6 isComplete isFactory isOriginDeclaration isRedirecting redirected (nameOffset:50) (firstTokenOffset:42) (offset:50)
              element: <testLibrary>::@extension::E::@constructor::redirected
              factoryKeywordOffset: 42
              typeName: null
            #F7 isComplete isFactory isOriginDeclaration named (nameOffset:84) (firstTokenOffset:76) (offset:84)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 76
              typeName: null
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
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F4
      typeParameters
        #E1 V
          firstFragment: #F5
      extendedType: A<V>
      onDeclaration: <testLibrary>::@class::A
      constructors
        hasEnclosingTypeParameterReference isFactory isOriginDeclaration isRedirecting redirected
          reference: <testLibrary>::@extension::E::@constructor::redirected
          firstFragment: #F6
          returnType: A<V>
          redirectedConstructor: SubstitutedConstructorElementImpl
            baseElement: <testLibrary>::@extension::E::@constructor::named
            substitution: {V: V}
        hasEnclosingTypeParameterReference isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F7
          returnType: A<V>
''');
  }

  test_constructor_factoryHead_sameAsExtended() async {
    var library = await buildLibrary(r'''
class A {
  A();
}
extension E on A {
  factory A() => throw 0;
}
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
            #F2 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:12)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 12
      extensions
        #F3 extension E (nameOffset:29) (firstTokenOffset:19) (offset:29)
          element: <testLibrary>::@extension::E
          constructors
            #F4 isComplete isFactory isOriginDeclaration A (nameOffset:48) (firstTokenOffset:40) (offset:48)
              element: <testLibrary>::@extension::E::@constructor::A
              factoryKeywordOffset: 40
              typeName: null
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F3
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
      constructors
        isFactory isOriginDeclaration A
          reference: <testLibrary>::@extension::E::@constructor::A
          firstFragment: #F4
          returnType: A
''');
  }

  test_constructor_factoryHead_sameAsExtension() async {
    var library = await buildLibrary(r'''
class A {
  A();
}
extension E on A {
  factory E() => throw 0;
}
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
            #F2 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:12)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 12
      extensions
        #F3 extension E (nameOffset:29) (firstTokenOffset:19) (offset:29)
          element: <testLibrary>::@extension::E
          constructors
            #F4 isComplete isFactory isOriginDeclaration E (nameOffset:48) (firstTokenOffset:40) (offset:48)
              element: <testLibrary>::@extension::E::@constructor::E
              factoryKeywordOffset: 40
              typeName: null
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F3
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
      constructors
        isFactory isOriginDeclaration E
          reference: <testLibrary>::@extension::E::@constructor::E
          firstFragment: #F4
          returnType: A
''');
  }

  test_constructor_factoryHead_unnamed() async {
    var library = await buildLibrary(r'''
class A {
  A();
}
extension E on A {
  factory () => throw 0;
}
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
            #F2 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:12)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 12
      extensions
        #F3 extension E (nameOffset:29) (firstTokenOffset:19) (offset:29)
          element: <testLibrary>::@extension::E
          constructors
            #F4 isComplete isFactory isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:40) (offset:40)
              element: <testLibrary>::@extension::E::@constructor::new
              factoryKeywordOffset: 40
              typeName: null
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F3
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
      constructors
        isFactory isOriginDeclaration new
          reference: <testLibrary>::@extension::E::@constructor::new
          firstFragment: #F4
          returnType: A
''');
  }

  test_constructor_typeName_extended_factory_named() async {
    var library = await buildLibrary(r'''
class A {
  A();
}
extension E on A {
  factory A.named() => throw 0;
}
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
            #F2 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:12)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 12
      extensions
        #F3 extension E (nameOffset:29) (firstTokenOffset:19) (offset:29)
          element: <testLibrary>::@extension::E
          constructors
            #F4 isComplete isFactory isOriginDeclaration named (nameOffset:50) (firstTokenOffset:40) (offset:50)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 40
              typeName: A
              typeNameOffset: 48
              periodOffset: 49
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F3
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
      constructors
        isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F4
          returnType: A
''');
  }

  test_constructor_typeName_extended_factory_new() async {
    var library = await buildLibrary(r'''
class A {
  A();
}
extension E on A {
  factory A.new() => throw 0;
}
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
            #F2 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:12)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 12
      extensions
        #F3 extension E (nameOffset:29) (firstTokenOffset:19) (offset:29)
          element: <testLibrary>::@extension::E
          constructors
            #F4 isComplete isFactory isOriginDeclaration new (nameOffset:50) (firstTokenOffset:40) (offset:50)
              element: <testLibrary>::@extension::E::@constructor::new
              factoryKeywordOffset: 40
              typeName: A
              typeNameOffset: 48
              periodOffset: 49
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F3
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
      constructors
        isFactory isOriginDeclaration new
          reference: <testLibrary>::@extension::E::@constructor::new
          firstFragment: #F4
          returnType: A
''');
  }

  test_extension_augmentation_chain_noIntroductoryDeclaration() async {
    var library = await buildLibrary(r'''
augment extension A {
  void foo1() {}
}

augment extension A {
  void foo2() {}
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 isAugmentation extension A (nameOffset:18) (firstTokenOffset:0) (offset:18)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          methods
            #F3 isComplete isOriginDeclaration foo1 (nameOffset:29) (firstTokenOffset:24) (offset:29)
              element: <testLibrary>::@extension::A::@method::foo1
        #F2 isAugmentation extension A (nameOffset:60) (firstTokenOffset:42) (offset:60)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          methods
            #F4 isComplete isOriginDeclaration foo2 (nameOffset:71) (firstTokenOffset:66) (offset:71)
              element: <testLibrary>::@extension::A::@method::foo2
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: InvalidType
      onDeclaration: <null>
      methods
        isOriginDeclaration foo1
          reference: <testLibrary>::@extension::A::@method::foo1
          firstFragment: #F3
          returnType: void
        isOriginDeclaration foo2
          reference: <testLibrary>::@extension::A::@method::foo2
          firstFragment: #F4
          returnType: void
''');
  }

  test_extension_augmentation_chain_twoDeclarations() async {
    var library = await buildLibrary(r'''
extension A on int {}

augment extension A {}

augment extension A {}
''');

    configuration.withExportScope = true;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
        #F2 isAugmentation extension A (nameOffset:41) (firstTokenOffset:23) (offset:41)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          nextFragment: #F3
        #F3 isAugmentation extension A (nameOffset:65) (firstTokenOffset:47) (offset:65)
          element: <testLibrary>::@extension::A
          previousFragment: #F2
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
  exportEntries
    declared <testLibrary>::@extension::A
  exportNamespace
    A: <testLibrary>::@extension::A
''');
  }

  test_extension_augmentation_sameName_class_class() async {
    var library = await buildLibrary(r'''
extension A on int {}

augment class A {}

augment class A {}
''');

    configuration.withConstructors = false;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 isAugmentation class A (nameOffset:37) (firstTokenOffset:23) (offset:37)
          element: <testLibrary>::@class::A
          nextFragment: #F2
        #F2 isAugmentation class A (nameOffset:57) (firstTokenOffset:43) (offset:57)
          element: <testLibrary>::@class::A
          previousFragment: #F1
      extensions
        #F3 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      previousFragmentOfDifferentKind: #F3
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F3
      extendedType: int
      onDeclaration: dart:core::@class::int
''');
  }

  test_extension_augmentation_sameName_class_extension() async {
    var library = await buildLibrary(r'''
extension A on int {}

augment class A {}

augment extension A {}
''');

    configuration.withConstructors = false;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 isAugmentation class A (nameOffset:37) (firstTokenOffset:23) (offset:37)
          element: <testLibrary>::@class::A
      extensions
        #F2 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
        #F3 isAugmentation extension A (nameOffset:61) (firstTokenOffset:43) (offset:61)
          element: <testLibrary>::@extension::A#1
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      previousFragmentOfDifferentKind: #F2
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F2
      extendedType: int
      onDeclaration: dart:core::@class::int
    extension A
      reference: <testLibrary>::@extension::A#1
      firstFragment: #F3
      previousFragmentOfDifferentKind: #F1
      extendedType: InvalidType
      onDeclaration: <null>
''');
  }

  test_extension_documented_tripleSlash() async {
    var library = await buildLibrary(r'''
/// aaa
/// bbbb
/// cc
extension E on int {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:34) (firstTokenOffset:0) (offset:34)
          element: <testLibrary>::@extension::E
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      documentationComment: /// aaa\n/// bbbb\n/// cc
      extendedType: int
      onDeclaration: dart:core::@class::int
''');
  }

  test_extension_emptyBody() async {
    var library = await buildLibrary(r'''
extension E on int;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
''');
  }

  test_extension_emptyBody_beforePrimaryConstructors() async {
    var library = await buildLibrary(r'''
// %before-language-feature: primary-constructors
extension E on int;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:26) (firstTokenOffset:16) (offset:26)
          element: <testLibrary>::@extension::E
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
''');
  }

  test_extension_extendedType_recordType() async {
    var library = await buildLibrary(r'''
extension E on (int, String) {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: (int, String)
      onDeclaration: <null>
''');
  }

  test_extension_lazy_all_constructors() async {
    var library = await buildLibrary(r'''
class A {}
extension E on A {
  factory foo() => throw 0;
}
''');

    var constructors = library.getExtension('E')!.constructors;
    expect(constructors, hasLength(1));
  }

  test_extension_lazy_all_fields() async {
    var library = await buildLibrary(r'''
extension E on int {
  static int foo = 42;
}
''');

    var fields = library.getExtension('E')!.fields;
    expect(fields, hasLength(1));
  }

  test_extension_lazy_all_getters() async {
    var library = await buildLibrary(r'''
extension E on int {
  int get foo => 0;
}
''');

    var getters = library.getExtension('E')!.getters;
    expect(getters, hasLength(1));
  }

  test_extension_lazy_all_methods() async {
    var library = await buildLibrary(r'''
extension E on int {
  void foo() {}
}
''');

    var methods = library.getExtension('E')!.methods;
    expect(methods, hasLength(1));
  }

  test_extension_lazy_all_setters() async {
    var library = await buildLibrary(r'''
extension E on int {
  set foo(int _) {}
}
''');

    var setters = library.getExtension('E')!.setters;
    expect(setters, hasLength(1));
  }

  test_extension_lazy_byReference_constructor() async {
    var library = await buildLibrary(r'''
class A {}
extension E on A {
  factory foo() => throw 0;
}
''');
    // Test ensureReadMembers() in LinkedElementFactory.
    var E = library.getExtension('E')!;
    var foo = getConstructorElementOfReference(E, 'foo');
    expect(foo.name, 'foo');
  }

  test_extension_lazy_byReference_field() async {
    var library = await buildLibrary(r'''
extension E on int {
  static int foo = 42;
}
''');
    // Test ensureReadMembers() in LinkedElementFactory.
    var E = library.getExtension('E')!;
    var foo = getFieldElementOfReference(E, 'foo');
    expect(foo.name, 'foo');
  }

  test_extension_lazy_byReference_getter() async {
    var library = await buildLibrary(r'''
extension E on int {
  int get foo => 0;
}
''');
    // Test ensureReadMembers() in LinkedElementFactory.
    var E = library.getExtension('E')!;
    var foo = getGetterElementOfReference(E, 'foo');
    expect(foo.name, 'foo');
  }

  test_extension_lazy_byReference_method() async {
    var library = await buildLibrary(r'''
extension E on int {
  void foo() {}
}
''');
    // Test ensureReadMembers() in LinkedElementFactory.
    var E = library.getExtension('E')!;
    var foo = getMethodElementOfReference(E, 'foo');
    expect(foo.name, 'foo');
  }

  test_extension_lazy_byReference_setter() async {
    var library = await buildLibrary(r'''
extension E on int {
  set foo(int _) {}
}
''');
    // Test ensureReadMembers() in LinkedElementFactory.
    var E = library.getExtension('E')!;
    var foo = getSetterElementOfReference(E, 'foo');
    expect(foo.name, 'foo');
  }

  test_extension_metadata() async {
    var library = await buildLibrary(r'''
const a = null;

class A {}

@a
@Object()
extension E on A {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class A (nameOffset:23) (firstTokenOffset:17) (offset:23)
          element: <testLibrary>::@class::A
          constructors
            #F2 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:23)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
      extensions
        #F3 extension E (nameOffset:52) (firstTokenOffset:29) (offset:52)
          element: <testLibrary>::@extension::E
          metadata
            annotation_0: Annotation
              atSign: @ @29
              expression: UnqualifiedNameExpression
                name: a @30
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@getter::a
                  type: dynamic
                staticType: dynamic
              name: SimpleIdentifier
                token: a @30
                element: <testLibrary>::@getter::a
                staticType: null
              element: <testLibrary>::@getter::a
            annotation_1: Annotation
              atSign: @ @32
              expression: TypeQualifiedConstructorInvocation
                constructorReference: ConstructorReference2
                  qualifier: ConstructorQualifier
                    name: Object @33
                    element: dart:core::@class::Object
                    type: Object
                  element: dart:core::@class::Object::@constructor::new
                argumentList: ArgumentList
                  leftParenthesis: ( @39
                  rightParenthesis: ) @40
                staticType: Object
              name: SimpleIdentifier
                token: Object @33
                element: dart:core::@class::Object
                staticType: null
              arguments: ArgumentList
                leftParenthesis: ( @39
                rightParenthesis: ) @40
              element: dart:core::@class::Object::@constructor::new
      topLevelVariables
        #F4 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            NullLiteral
              literal: null @10
              staticType: Null
          inducedGetter: #F5
      getters
        #F5 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::a
          inducingVariable: #F4
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F3
      metadata
        annotation_0
        annotation_1
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F4
      type: dynamic
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F5
      returnType: dynamic
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_extension_metadata_scope() async {
    var library = await buildLibrary(r'''
const foo = 0;

@foo
extension E<@foo T> on int {
  static const foo = 1;
  @foo
  void bar() {}
}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:31) (firstTokenOffset:16) (offset:31)
          element: <testLibrary>::@extension::E
          metadata
            annotation_0: Annotation
              atSign: @ @16
              expression: UnqualifiedNameExpression
                name: foo @17
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@getter::foo
                  type: int
                staticType: int
              name: SimpleIdentifier
                token: foo @17
                element: <testLibrary>::@getter::foo
                staticType: null
              element: <testLibrary>::@getter::foo
          typeParameters
            #F2 T (nameOffset:38) (firstTokenOffset:33) (offset:38)
              element: #E0 T
              metadata
                annotation_1: Annotation
                  atSign: @ @33
                  expression: UnqualifiedNameExpression
                    name: foo @34
                    resolution: GetterInvocationResolution
                      element: <testLibrary>::@getter::foo
                      type: int
                    staticType: int
                  name: SimpleIdentifier
                    token: foo @34
                    element: <testLibrary>::@getter::foo
                    staticType: null
                  element: <testLibrary>::@getter::foo
          fields
            #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic foo (nameOffset:65) (firstTokenOffset:65) (offset:65)
              element: <testLibrary>::@extension::E::@field::foo
              constantInitializer2: expression_0
                IntegerLiteral
                  literal: 1 @71
                  staticType: int
              inducedGetter: #F4
          getters
            #F4 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:65)
              element: <testLibrary>::@extension::E::@getter::foo
              inducingVariable: #F3
          methods
            #F5 isComplete isOriginDeclaration bar (nameOffset:88) (firstTokenOffset:76) (offset:88)
              element: <testLibrary>::@extension::E::@method::bar
              metadata
                annotation_2: Annotation
                  atSign: @ @76
                  expression: UnqualifiedNameExpression
                    name: foo @77
                    resolution: GetterInvocationResolution
                      element: <testLibrary>::@extension::E::@getter::foo
                      type: int
                    staticType: int
                  name: SimpleIdentifier
                    token: foo @77
                    element: <testLibrary>::@extension::E::@getter::foo
                    staticType: null
                  element: <testLibrary>::@extension::E::@getter::foo
      topLevelVariables
        #F6 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic foo (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::foo
          constantInitializer2: expression_1
            IntegerLiteral
              literal: 0 @12
              staticType: int
          inducedGetter: #F7
      getters
        #F7 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::foo
          inducingVariable: #F6
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      metadata
        annotation_0
      typeParameters
        #E0 T
          firstFragment: #F2
          metadata
            annotation_1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer foo
          reference: <testLibrary>::@extension::E::@field::foo
          firstFragment: #F3
          type: int
          constantInitializer2: expression_0
          getter: <testLibrary>::@extension::E::@getter::foo
      getters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@extension::E::@getter::foo
          firstFragment: #F4
          returnType: int
          variable: <testLibrary>::@extension::E::@field::foo
      methods
        isOriginDeclaration bar
          reference: <testLibrary>::@extension::E::@method::bar
          firstFragment: #F5
          metadata
            annotation_2
          returnType: void
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer foo
      reference: <testLibrary>::@topLevelVariable::foo
      firstFragment: #F6
      type: int
      constantInitializer2: expression_1
      getter: <testLibrary>::@getter::foo
  getters
    isOriginVariable isStatic foo
      reference: <testLibrary>::@getter::foo
      firstFragment: #F7
      returnType: int
      variable: <testLibrary>::@topLevelVariable::foo
''');
  }

  test_extension_onClause_augmentation() async {
    var library = await buildLibrary(r'''
extension A on int {}

augment extension A on double {}
''');

    configuration.withExportScope = true;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
        #F2 isAugmentation extension A (nameOffset:41) (firstTokenOffset:23) (offset:41)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
  exportEntries
    declared <testLibrary>::@extension::A
  exportNamespace
    A: <testLibrary>::@extension::A
''');
  }

  test_extension_onDeclaration_class() async {
    var library = await buildLibrary(r'''
class A {}

extension E on A {}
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
      extensions
        #F3 extension E (nameOffset:22) (firstTokenOffset:12) (offset:22)
          element: <testLibrary>::@extension::E
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F3
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
''');
  }

  test_extension_onDeclaration_dynamic() async {
    var library = await buildLibrary(r'''
extension E on dynamic {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: dynamic
      onDeclaration: <null>
''');
  }

  test_extension_onDeclaration_enum() async {
    var library = await buildLibrary(r'''
enum A { foo }

extension E on A {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      enums
        #F1 enum A (nameOffset:5) (firstTokenOffset:0) (offset:5)
          element: <testLibrary>::@enum::A
          fields
            #F2 hasImplicitType hasInitializer isConst isEnumConstant isOriginDeclaration isStatic foo (nameOffset:9) (firstTokenOffset:9) (offset:9)
              element: <testLibrary>::@enum::A::@field::foo
              constantInitializer2: expression_0
                TypeQualifiedConstructorInvocation
                  constructorReference: ConstructorReference2
                    qualifier: ConstructorQualifier
                      name: A @-1
                      element: <testLibrary>::@enum::A
                      type: A
                    element: <testLibrary>::@enum::A::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @0
                    rightParenthesis: ) @0
                  staticType: A
              constantInitializer: expression_1
                InstanceCreationExpression
                  constructorName: ConstructorName
                    type: NamedType
                      name: A @-1
                      element: <testLibrary>::@enum::A
                      type: A
                    element: <testLibrary>::@enum::A::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @0
                    rightParenthesis: ) @0
                  staticType: A
              inducedGetter: #F3
            #F4 isConst isOriginEnumValues isStatic values (nameOffset:<null>) (firstTokenOffset:<null>) (offset:5)
              element: <testLibrary>::@enum::A::@field::values
              constantInitializer2: expression_2
                ListLiteral
                  leftBracket: [ @0
                  elements2
                    UnqualifiedNameExpression
                      name: foo @-1
                      resolution: GetterInvocationResolution
                        element: <testLibrary>::@enum::A::@getter::foo
                        type: A
                      staticType: A
                  elements(v1)
                    SimpleIdentifier
                      token: foo @-1
                      element: <testLibrary>::@enum::A::@getter::foo
                      staticType: A
                  rightBracket: ] @0
                  staticType: List<A>
              inducedGetter: #F5
          constructors
            #F6 isConst isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:5)
              element: <testLibrary>::@enum::A::@constructor::new
              typeName: A
          getters
            #F3 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:9)
              element: <testLibrary>::@enum::A::@getter::foo
              inducingVariable: #F2
            #F5 isComplete isOriginVariable isStatic values (nameOffset:<null>) (firstTokenOffset:<null>) (offset:5)
              element: <testLibrary>::@enum::A::@getter::values
              inducingVariable: #F4
      extensions
        #F7 extension E (nameOffset:26) (firstTokenOffset:16) (offset:26)
          element: <testLibrary>::@extension::E
  enums
    isSimplyBounded enum A
      reference: <testLibrary>::@enum::A
      firstFragment: #F1
      supertype: Enum
      fields
        hasImplicitType hasInitializer isConst isEnumConstant isOriginDeclaration isStatic isTypeInferredFromInitializer foo
          reference: <testLibrary>::@enum::A::@field::foo
          firstFragment: #F2
          type: A
          constantInitializer2: expression_0
          constantInitializer: expression_1
          getter: <testLibrary>::@enum::A::@getter::foo
        isConst isOriginEnumValues isStatic values
          reference: <testLibrary>::@enum::A::@field::values
          firstFragment: #F4
          type: List<A>
          constantInitializer2: expression_2
          getter: <testLibrary>::@enum::A::@getter::values
      constructors
        isConst isOriginImplicitDefault new
          reference: <testLibrary>::@enum::A::@constructor::new
          firstFragment: #F6
          superConstructor: dart:core::@class::Enum::@constructor::new
      getters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@enum::A::@getter::foo
          firstFragment: #F3
          returnType: A
          variable: <testLibrary>::@enum::A::@field::foo
        isOriginVariable isStatic values
          reference: <testLibrary>::@enum::A::@getter::values
          firstFragment: #F5
          returnType: List<A>
          variable: <testLibrary>::@enum::A::@field::values
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F7
      extendedType: A
      onDeclaration: <testLibrary>::@enum::A
''');
  }

  test_extension_onDeclaration_extensionType() async {
    var library = await buildLibrary(r'''
extension type A(Object? it) {}

extension E on A {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:43) (firstTokenOffset:33) (offset:43)
          element: <testLibrary>::@extension::E
      extensionTypes
        #F2 extension type A (nameOffset:15) (firstTokenOffset:0) (offset:15)
          element: <testLibrary>::@extensionType::A
          fields
            #F3 isFinal isOriginDeclaringFormalParameter it (nameOffset:<null>) (firstTokenOffset:<null>) (offset:15)
              element: <testLibrary>::@extensionType::A::@field::it
              inducedGetter: #F4
          constructors
            #F5 isComplete isOriginDeclaration isPrimary new (nameOffset:<null>) (firstTokenOffset:15) (offset:15)
              element: <testLibrary>::@extensionType::A::@constructor::new
              typeName: A
              typeNameOffset: 15
              primaryHeaderCodeRange: 16 + 12
              formalParameters
                #F6 requiredPositional isDeclaring isFinal isOriginDeclaration this.it (nameOffset:25) (firstTokenOffset:17) (offset:25)
                  element: <testLibrary>::@extensionType::A::@constructor::new::@formalParameter::it
          getters
            #F4 isComplete isOriginVariable it (nameOffset:<null>) (firstTokenOffset:<null>) (offset:15)
              element: <testLibrary>::@extensionType::A::@getter::it
              inducingVariable: #F3
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: A
      onDeclaration: <testLibrary>::@extensionType::A
  extensionTypes
    isSimplyBounded extension type A
      reference: <testLibrary>::@extensionType::A
      firstFragment: #F2
      representation: <testLibrary>::@extensionType::A::@field::it
      primaryConstructor: <testLibrary>::@extensionType::A::@constructor::new
      typeErasure: Object?
      fields
        isFinal isOriginDeclaringFormalParameter it
          reference: <testLibrary>::@extensionType::A::@field::it
          firstFragment: #F3
          type: Object?
          getter: <testLibrary>::@extensionType::A::@getter::it
          declaringFormalParameter: <testLibrary>::@extensionType::A::@constructor::new::@formalParameter::it
      constructors
        isExtensionTypeMember isOriginDeclaration isPrimary new
          reference: <testLibrary>::@extensionType::A::@constructor::new
          firstFragment: #F5
          formalParameters
            #E0 requiredPositional isDeclaring isFinal this.it
              firstFragment: #F6
              type: Object?
              field: <testLibrary>::@extensionType::A::@field::it
      getters
        isExtensionTypeMember isOriginVariable it
          reference: <testLibrary>::@extensionType::A::@getter::it
          firstFragment: #F4
          returnType: Object?
          variable: <testLibrary>::@extensionType::A::@field::it
''');
  }

  test_extension_onDeclaration_Function() async {
    var library = await buildLibrary(r'''
extension E on Function {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: Function
      onDeclaration: dart:core::@class::Function
''');
  }

  test_extension_onDeclaration_functionType() async {
    var library = await buildLibrary(r'''
extension E on void Function() {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: void Function()
      onDeclaration: <null>
''');
  }

  test_extension_onDeclaration_futureOr() async {
    var library = await buildLibrary(r'''
import 'dart:async';

extension E on FutureOr<int> {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        dart:async
      extensions
        #F1 extension E (nameOffset:32) (firstTokenOffset:22) (offset:32)
          element: <testLibrary>::@extension::E
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: FutureOr<int>
      onDeclaration: <null>
''');
  }

  test_extension_onDeclaration_mixin() async {
    var library = await buildLibrary(r'''
mixin A {}

extension E on A {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:22) (firstTokenOffset:12) (offset:22)
          element: <testLibrary>::@extension::E
      mixins
        #F2 mixin A (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@mixin::A
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: A
      onDeclaration: <testLibrary>::@mixin::A
  mixins
    isSimplyBounded mixin A
      reference: <testLibrary>::@mixin::A
      firstFragment: #F2
      superclassConstraints
        Object
''');
  }

  test_extension_onDeclaration_Never() async {
    var library = await buildLibrary(r'''
extension E on Never {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: Never
      onDeclaration: <null>
''');
  }

  test_extension_onDeclaration_Null() async {
    var library = await buildLibrary(r'''
extension E on Null {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: Null
      onDeclaration: dart:core::@class::Null
''');
  }

  test_extension_onDeclaration_nullable() async {
    var library = await buildLibrary(r'''
extension E on int? {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: int?
      onDeclaration: <null>
''');
  }

  test_extension_onDeclaration_Record() async {
    var library = await buildLibrary(r'''
extension E on Record {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: Record
      onDeclaration: dart:core::@class::Record
''');
  }

  test_extension_onDeclaration_recordType() async {
    var library = await buildLibrary(r'''
extension E on (int, int) {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: (int, int)
      onDeclaration: <null>
''');
  }

  test_extension_onDeclaration_typedef() async {
    var library = await buildLibrary(r'''
typedef A = int;

extension E on A {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:28) (firstTokenOffset:18) (offset:28)
          element: <testLibrary>::@extension::E
      typeAliases
        #F2 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: int
        alias: <testLibrary>::@typeAlias::A
      onDeclaration: dart:core::@class::int
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F2
      aliasedType: int
''');
  }

  test_extension_onDeclaration_typedef_nullable() async {
    var library = await buildLibrary(r'''
typedef A = int?;

extension E on A {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:29) (firstTokenOffset:19) (offset:29)
          element: <testLibrary>::@extension::E
      typeAliases
        #F2 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: int?
        alias: <testLibrary>::@typeAlias::A
      onDeclaration: <null>
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F2
      aliasedType: int?
''');
  }

  test_extension_onDeclaration_typedef_recordType() async {
    var library = await buildLibrary(r'''
typedef A = (int, int);

extension E on A {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:35) (firstTokenOffset:25) (offset:35)
          element: <testLibrary>::@extension::E
      typeAliases
        #F2 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: (int, int)
        alias: <testLibrary>::@typeAlias::A
      onDeclaration: <null>
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F2
      aliasedType: (int, int)
''');
  }

  test_extension_onDeclaration_typedef_typeParameter() async {
    var library = await buildLibrary(r'''
typedef A<T> = T;

extension E<U> on A<U> {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:29) (firstTokenOffset:19) (offset:29)
          element: <testLibrary>::@extension::E
          typeParameters
            #F2 U (nameOffset:31) (firstTokenOffset:31) (offset:31)
              element: #E0 U
      typeAliases
        #F3 A (nameOffset:8) (firstTokenOffset:0) (offset:8)
          element: <testLibrary>::@typeAlias::A
          typeParameters
            #F4 T (nameOffset:10) (firstTokenOffset:10) (offset:10)
              element: #E1 T
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      typeParameters
        #E0 U
          firstFragment: #F2
      extendedType: U
        alias: <testLibrary>::@typeAlias::A
          typeArguments
            U
      onDeclaration: <null>
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F3
      typeParameters
        #E1 T
          firstFragment: #F4
          variance: covariant
      aliasedType: T
''');
  }

  test_extension_onDeclaration_typeParameter() async {
    var library = await buildLibrary(r'''
extension E<X> on X {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
          typeParameters
            #F2 X (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: #E0 X
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      typeParameters
        #E0 X
          firstFragment: #F2
      extendedType: X
      onDeclaration: <null>
''');
  }

  test_extension_onDeclaration_unresolved() async {
    var library = await buildLibrary(r'''
extension E on Unknown {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: InvalidType
      onDeclaration: <null>
''');
  }

  test_extension_onDeclaration_void() async {
    var library = await buildLibrary(r'''
extension E on void {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: void
      onDeclaration: <null>
''');
  }

  test_extension_typeParameters() async {
    var library = await buildLibrary(r'''
extension E<T> on int {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
          typeParameters
            #F2 T (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: #E0 T
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      extendedType: int
      onDeclaration: dart:core::@class::int
''');
  }

  test_extension_typeParameters_augmentation_chain_count_111() async {
    var library = await buildLibrary(r'''
extension A<T> on int {}
augment extension A<T> {}
augment extension A<T> {}
''');

    configuration.withConstructors = false;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          typeParameters
            #F3 T (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: #E0 T
              nextFragment: #F4
        #F2 isAugmentation extension A (nameOffset:43) (firstTokenOffset:25) (offset:43)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          nextFragment: #F5
          typeParameters
            #F4 T (nameOffset:45) (firstTokenOffset:45) (offset:45)
              element: #E0 T
              previousFragment: #F3
              nextFragment: #F6
        #F5 isAugmentation extension A (nameOffset:69) (firstTokenOffset:51) (offset:69)
          element: <testLibrary>::@extension::A
          previousFragment: #F2
          typeParameters
            #F6 T (nameOffset:71) (firstTokenOffset:71) (offset:71)
              element: #E0 T
              previousFragment: #F4
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F3
      extendedType: int
      onDeclaration: dart:core::@class::int
''');
  }

  test_extension_typeParameters_augmentation_chain_count_112() async {
    var library = await buildLibrary(r'''
extension A<T> on int {}
augment extension A<T> {}
augment extension A<T, U> {}
''');

    configuration.withConstructors = false;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          typeParameters
            #F3 T (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: #E0 T
              nextFragment: #F4
            #F5 isOriginOtherFragmentOfEnclosing U (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: #E1 U
              nextFragment: #F6
        #F2 isAugmentation extension A (nameOffset:43) (firstTokenOffset:25) (offset:43)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          nextFragment: #F7
          typeParameters
            #F4 T (nameOffset:45) (firstTokenOffset:45) (offset:45)
              element: #E0 T
              previousFragment: #F3
              nextFragment: #F8
            #F6 isOriginOtherFragmentOfEnclosing U (nameOffset:<null>) (firstTokenOffset:<null>) (offset:43)
              element: #E1 U
              previousFragment: #F5
              nextFragment: #F9
        #F7 isAugmentation extension A (nameOffset:69) (firstTokenOffset:51) (offset:69)
          element: <testLibrary>::@extension::A
          previousFragment: #F2
          typeParameters
            #F8 T (nameOffset:71) (firstTokenOffset:71) (offset:71)
              element: #E0 T
              previousFragment: #F4
            #F9 U (nameOffset:74) (firstTokenOffset:74) (offset:74)
              element: #E1 U
              previousFragment: #F6
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F3
      extendedType: int
      onDeclaration: dart:core::@class::int
''');
  }

  test_extension_typeParameters_augmentation_chain_count_121() async {
    var library = await buildLibrary(r'''
extension A<T> on int {}
augment extension A<T, U> {}
augment extension A<T> {}
''');

    configuration.withConstructors = false;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          typeParameters
            #F3 T (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: #E0 T
              nextFragment: #F4
            #F5 isOriginOtherFragmentOfEnclosing U (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: #E1 U
              nextFragment: #F6
        #F2 isAugmentation extension A (nameOffset:43) (firstTokenOffset:25) (offset:43)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          nextFragment: #F7
          typeParameters
            #F4 T (nameOffset:45) (firstTokenOffset:45) (offset:45)
              element: #E0 T
              previousFragment: #F3
              nextFragment: #F8
            #F6 U (nameOffset:48) (firstTokenOffset:48) (offset:48)
              element: #E1 U
              previousFragment: #F5
              nextFragment: #F9
        #F7 isAugmentation extension A (nameOffset:72) (firstTokenOffset:54) (offset:72)
          element: <testLibrary>::@extension::A
          previousFragment: #F2
          typeParameters
            #F8 T (nameOffset:74) (firstTokenOffset:74) (offset:74)
              element: #E0 T
              previousFragment: #F4
            #F9 isOriginOtherFragmentOfEnclosing U (nameOffset:<null>) (firstTokenOffset:<null>) (offset:72)
              element: #E1 U
              previousFragment: #F6
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F3
      extendedType: int
      onDeclaration: dart:core::@class::int
''');
  }

  test_extension_typeParameters_augmentation_chain_count_123() async {
    var library = await buildLibrary(r'''
extension A<T> on int {}
augment extension A<T, U> {}
augment extension A<T, U, V> {}
''');

    configuration.withConstructors = false;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          typeParameters
            #F3 T (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: #E0 T
              nextFragment: #F4
            #F5 isOriginOtherFragmentOfEnclosing U (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: #E1 U
              nextFragment: #F6
            #F7 isOriginOtherFragmentOfEnclosing V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: #E2 V
              nextFragment: #F8
        #F2 isAugmentation extension A (nameOffset:43) (firstTokenOffset:25) (offset:43)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          nextFragment: #F9
          typeParameters
            #F4 T (nameOffset:45) (firstTokenOffset:45) (offset:45)
              element: #E0 T
              previousFragment: #F3
              nextFragment: #F10
            #F6 U (nameOffset:48) (firstTokenOffset:48) (offset:48)
              element: #E1 U
              previousFragment: #F5
              nextFragment: #F11
            #F8 isOriginOtherFragmentOfEnclosing V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:43)
              element: #E2 V
              previousFragment: #F7
              nextFragment: #F12
        #F9 isAugmentation extension A (nameOffset:72) (firstTokenOffset:54) (offset:72)
          element: <testLibrary>::@extension::A
          previousFragment: #F2
          typeParameters
            #F10 T (nameOffset:74) (firstTokenOffset:74) (offset:74)
              element: #E0 T
              previousFragment: #F4
            #F11 U (nameOffset:77) (firstTokenOffset:77) (offset:77)
              element: #E1 U
              previousFragment: #F6
            #F12 V (nameOffset:80) (firstTokenOffset:80) (offset:80)
              element: #E2 V
              previousFragment: #F8
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F3
      extendedType: int
      onDeclaration: dart:core::@class::int
''');
  }

  test_extension_typeParameters_augmentation_chain_count_211() async {
    var library = await buildLibrary(r'''
extension A<T, U> on int {}
augment extension A<T> {}
augment extension A<T> {}
''');

    configuration.withConstructors = false;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          typeParameters
            #F3 T (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: #E0 T
              nextFragment: #F4
            #F5 U (nameOffset:15) (firstTokenOffset:15) (offset:15)
              element: #E1 U
              nextFragment: #F6
        #F2 isAugmentation extension A (nameOffset:46) (firstTokenOffset:28) (offset:46)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          nextFragment: #F7
          typeParameters
            #F4 T (nameOffset:48) (firstTokenOffset:48) (offset:48)
              element: #E0 T
              previousFragment: #F3
              nextFragment: #F8
            #F6 isOriginOtherFragmentOfEnclosing U (nameOffset:<null>) (firstTokenOffset:<null>) (offset:46)
              element: #E1 U
              previousFragment: #F5
              nextFragment: #F9
        #F7 isAugmentation extension A (nameOffset:72) (firstTokenOffset:54) (offset:72)
          element: <testLibrary>::@extension::A
          previousFragment: #F2
          typeParameters
            #F8 T (nameOffset:74) (firstTokenOffset:74) (offset:74)
              element: #E0 T
              previousFragment: #F4
            #F9 isOriginOtherFragmentOfEnclosing U (nameOffset:<null>) (firstTokenOffset:<null>) (offset:72)
              element: #E1 U
              previousFragment: #F6
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F3
        #E1 U
          firstFragment: #F5
      extendedType: int
      onDeclaration: dart:core::@class::int
''');
  }

  test_extension_typeParameters_augmentation_chain_count_212() async {
    var library = await buildLibrary(r'''
extension A<T, U> on int {}
augment extension A<T> {}
augment extension A<T, U> {}
''');

    configuration.withConstructors = false;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          typeParameters
            #F3 T (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: #E0 T
              nextFragment: #F4
            #F5 U (nameOffset:15) (firstTokenOffset:15) (offset:15)
              element: #E1 U
              nextFragment: #F6
        #F2 isAugmentation extension A (nameOffset:46) (firstTokenOffset:28) (offset:46)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          nextFragment: #F7
          typeParameters
            #F4 T (nameOffset:48) (firstTokenOffset:48) (offset:48)
              element: #E0 T
              previousFragment: #F3
              nextFragment: #F8
            #F6 isOriginOtherFragmentOfEnclosing U (nameOffset:<null>) (firstTokenOffset:<null>) (offset:46)
              element: #E1 U
              previousFragment: #F5
              nextFragment: #F9
        #F7 isAugmentation extension A (nameOffset:72) (firstTokenOffset:54) (offset:72)
          element: <testLibrary>::@extension::A
          previousFragment: #F2
          typeParameters
            #F8 T (nameOffset:74) (firstTokenOffset:74) (offset:74)
              element: #E0 T
              previousFragment: #F4
            #F9 U (nameOffset:77) (firstTokenOffset:77) (offset:77)
              element: #E1 U
              previousFragment: #F6
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F3
        #E1 U
          firstFragment: #F5
      extendedType: int
      onDeclaration: dart:core::@class::int
''');
  }

  test_extension_typeParameters_bound() async {
    var library = await buildLibrary(r'''
extension E<T extends num> on int {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
          typeParameters
            #F2 T (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: #E0 T
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
          bound: num
      extendedType: int
      onDeclaration: dart:core::@class::int
''');
  }

  test_extension_unnamed() async {
    var library = await buildLibrary(r'''
extension on int {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension <null-name> (nameOffset:<null>) (firstTokenOffset:0) (offset:0)
          element: <testLibrary>::@extension::#0
  extensions
    extension <null-name>
      reference: <testLibrary>::@extension::#0
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
''');
  }

  test_extension_unnamed_augmentation() async {
    var library = await buildLibrary(r'''
extension on int {}

augment extension {}

augment extension {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension <null-name> (nameOffset:<null>) (firstTokenOffset:0) (offset:0)
          element: <testLibrary>::@extension::#0
        #F2 isAugmentation extension <null-name> (nameOffset:<null>) (firstTokenOffset:21) (offset:29)
          element: <testLibrary>::@extension::#1
        #F3 isAugmentation extension <null-name> (nameOffset:<null>) (firstTokenOffset:43) (offset:51)
          element: <testLibrary>::@extension::#2
  extensions
    extension <null-name>
      reference: <testLibrary>::@extension::#0
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
    extension <null-name>
      reference: <testLibrary>::@extension::#1
      firstFragment: #F2
      extendedType: InvalidType
      onDeclaration: <null>
    extension <null-name>
      reference: <testLibrary>::@extension::#2
      firstFragment: #F3
      extendedType: InvalidType
      onDeclaration: <null>
''');
  }

  test_extension_unnamed_documentation() async {
    var library = await buildLibrary(r'''
/// Documentation.
extension on int {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension <null-name> (nameOffset:<null>) (firstTokenOffset:0) (offset:19)
          element: <testLibrary>::@extension::#0
  extensions
    extension <null-name>
      reference: <testLibrary>::@extension::#0
      firstFragment: #F1
      documentationComment: /// Documentation.
      extendedType: int
      onDeclaration: dart:core::@class::int
''');
  }

  test_extension_unnamed_metadata() async {
    var library = await buildLibrary(r'''
@deprecated
extension on int {}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension <null-name> (nameOffset:<null>) (firstTokenOffset:0) (offset:12)
          element: <testLibrary>::@extension::#0
          metadata
            annotation_0: Annotation
              atSign: @ @0
              expression: UnqualifiedNameExpression
                name: deprecated @1
                resolution: GetterInvocationResolution
                  element: dart:core::@getter::deprecated
                  type: Deprecated
                staticType: Deprecated
              name: SimpleIdentifier
                token: deprecated @1
                element: dart:core::@getter::deprecated
                staticType: null
              element: dart:core::@getter::deprecated
  extensions
    extension <null-name>
      reference: <testLibrary>::@extension::#0
      firstFragment: #F1
      metadata
        annotation_0
      extendedType: int
      onDeclaration: dart:core::@class::int
''');
  }

  test_field_augmentation_add() async {
    var library = await buildLibrary(r'''
extension A on int {
  static int foo1 = 0;
}

augment extension A {
  static int foo2 = 0;
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          fields
            #F3 hasInitializer isOriginDeclaration isStatic foo1 (nameOffset:34) (firstTokenOffset:34) (offset:34)
              element: <testLibrary>::@extension::A::@field::foo1
              inducedGetter: #F4
              inducedSetter: #F5
          getters
            #F4 isComplete isOriginVariable isStatic foo1 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
              element: <testLibrary>::@extension::A::@getter::foo1
              inducingVariable: #F3
          setters
            #F5 isComplete isOriginVariable isStatic foo1 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
              element: <testLibrary>::@extension::A::@setter::foo1
              inducingVariable: #F3
              formalParameters
                #F6 requiredPositional value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
                  element: <testLibrary>::@extension::A::@setter::foo1::@formalParameter::value
        #F2 isAugmentation extension A (nameOffset:65) (firstTokenOffset:47) (offset:65)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          fields
            #F7 hasInitializer isOriginDeclaration isStatic foo2 (nameOffset:82) (firstTokenOffset:82) (offset:82)
              element: <testLibrary>::@extension::A::@field::foo2
              inducedGetter: #F8
              inducedSetter: #F9
          getters
            #F8 isComplete isOriginVariable isStatic foo2 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:82)
              element: <testLibrary>::@extension::A::@getter::foo2
              inducingVariable: #F7
          setters
            #F9 isComplete isOriginVariable isStatic foo2 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:82)
              element: <testLibrary>::@extension::A::@setter::foo2
              inducingVariable: #F7
              formalParameters
                #F10 requiredPositional value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:82)
                  element: <testLibrary>::@extension::A::@setter::foo2::@formalParameter::value
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        hasInitializer isOriginDeclaration isStatic foo1
          reference: <testLibrary>::@extension::A::@field::foo1
          firstFragment: #F3
          type: int
          getter: <testLibrary>::@extension::A::@getter::foo1
          setter: <testLibrary>::@extension::A::@setter::foo1
        hasInitializer isOriginDeclaration isStatic foo2
          reference: <testLibrary>::@extension::A::@field::foo2
          firstFragment: #F7
          type: int
          getter: <testLibrary>::@extension::A::@getter::foo2
          setter: <testLibrary>::@extension::A::@setter::foo2
      getters
        isOriginVariable isStatic foo1
          reference: <testLibrary>::@extension::A::@getter::foo1
          firstFragment: #F4
          returnType: int
          variable: <testLibrary>::@extension::A::@field::foo1
        isOriginVariable isStatic foo2
          reference: <testLibrary>::@extension::A::@getter::foo2
          firstFragment: #F8
          returnType: int
          variable: <testLibrary>::@extension::A::@field::foo2
      setters
        isOriginVariable isStatic foo1
          reference: <testLibrary>::@extension::A::@setter::foo1
          firstFragment: #F5
          formalParameters
            #E0 requiredPositional value
              firstFragment: #F6
              type: int
          returnType: void
          variable: <testLibrary>::@extension::A::@field::foo1
        isOriginVariable isStatic foo2
          reference: <testLibrary>::@extension::A::@setter::foo2
          firstFragment: #F9
          formalParameters
            #E1 requiredPositional value
              firstFragment: #F10
              type: int
          returnType: void
          variable: <testLibrary>::@extension::A::@field::foo2
''');
  }

  test_field_augmentation_chain() async {
    var library = await buildLibrary(r'''
extension A on int {
  static int foo = 0;
}

augment extension A {
  augment static int foo = 1;
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          fields
            #F3 hasInitializer isOriginDeclaration isStatic foo (nameOffset:34) (firstTokenOffset:34) (offset:34)
              element: <testLibrary>::@extension::A::@field::foo
              inducedGetter: #F4
              inducedSetter: #F5
              nextFragment: #F6
          getters
            #F4 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
              element: <testLibrary>::@extension::A::@getter::foo
              inducingVariable: #F3
              nextFragment: #F7
          setters
            #F5 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
              element: <testLibrary>::@extension::A::@setter::foo
              inducingVariable: #F3
              formalParameters
                #F8 requiredPositional value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
                  element: <testLibrary>::@extension::A::@setter::foo::@formalParameter::value
                  nextFragment: #F9
              nextFragment: #F10
        #F2 isAugmentation extension A (nameOffset:64) (firstTokenOffset:46) (offset:64)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          fields
            #F6 hasInitializer isAugmentation isOriginDeclaration isStatic foo (nameOffset:89) (firstTokenOffset:89) (offset:89)
              element: <testLibrary>::@extension::A::@field::foo
              inducedGetter: #F7
              inducedSetter: #F10
              previousFragment: #F3
          getters
            #F7 isAugmentation isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:89)
              element: <testLibrary>::@extension::A::@getter::foo
              inducingVariable: #F6
              previousFragment: #F4
          setters
            #F10 isAugmentation isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:89)
              element: <testLibrary>::@extension::A::@setter::foo
              inducingVariable: #F6
              formalParameters
                #F9 requiredPositional value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:89)
                  element: <testLibrary>::@extension::A::@setter::foo::@formalParameter::value
                  previousFragment: #F8
              previousFragment: #F5
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        hasInitializer isOriginDeclaration isStatic foo
          reference: <testLibrary>::@extension::A::@field::foo
          firstFragment: #F3
          type: int
          getter: <testLibrary>::@extension::A::@getter::foo
          setter: <testLibrary>::@extension::A::@setter::foo
      getters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@extension::A::@getter::foo
          firstFragment: #F4
          returnType: int
          variable: <testLibrary>::@extension::A::@field::foo
      setters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@extension::A::@setter::foo
          firstFragment: #F5
          formalParameters
            #E0 requiredPositional value
              firstFragment: #F8
              type: int
          returnType: void
          variable: <testLibrary>::@extension::A::@field::foo
''');
  }

  test_field_augmentation_chain_afterGetter() async {
    var library = await buildLibrary(r'''
extension A on int {
  static int foo = 0;
}

augment extension A {
  augment static int get foo => 1;
}

augment extension A {
  augment static int foo = 2;
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          fields
            #F3 hasInitializer isOriginDeclaration isStatic foo (nameOffset:34) (firstTokenOffset:34) (offset:34)
              element: <testLibrary>::@extension::A::@field::foo
              inducedGetter: #F4
              inducedSetter: #F5
              nextFragment: #F6
          getters
            #F4 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
              element: <testLibrary>::@extension::A::@getter::foo
              inducingVariable: #F3
              nextFragment: #F7
          setters
            #F5 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
              element: <testLibrary>::@extension::A::@setter::foo
              inducingVariable: #F3
              formalParameters
                #F8 requiredPositional value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
                  element: <testLibrary>::@extension::A::@setter::foo::@formalParameter::value
                  nextFragment: #F9
              nextFragment: #F10
        #F2 isAugmentation extension A (nameOffset:64) (firstTokenOffset:46) (offset:64)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          nextFragment: #F11
          getters
            #F7 isAugmentation isComplete isOriginDeclaration isStatic foo (nameOffset:93) (firstTokenOffset:70) (offset:93)
              element: <testLibrary>::@extension::A::@getter::foo
              previousFragment: #F4
              nextFragment: #F12
        #F11 isAugmentation extension A (nameOffset:124) (firstTokenOffset:106) (offset:124)
          element: <testLibrary>::@extension::A
          previousFragment: #F2
          fields
            #F6 hasInitializer isAugmentation isOriginDeclaration isStatic foo (nameOffset:149) (firstTokenOffset:149) (offset:149)
              element: <testLibrary>::@extension::A::@field::foo
              inducedGetter: #F12
              inducedSetter: #F10
              previousFragment: #F3
          getters
            #F12 isAugmentation isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:149)
              element: <testLibrary>::@extension::A::@getter::foo
              inducingVariable: #F6
              previousFragment: #F7
          setters
            #F10 isAugmentation isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:149)
              element: <testLibrary>::@extension::A::@setter::foo
              inducingVariable: #F6
              formalParameters
                #F9 requiredPositional value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:149)
                  element: <testLibrary>::@extension::A::@setter::foo::@formalParameter::value
                  previousFragment: #F8
              previousFragment: #F5
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        hasInitializer isOriginDeclaration isStatic foo
          reference: <testLibrary>::@extension::A::@field::foo
          firstFragment: #F3
          type: int
          getter: <testLibrary>::@extension::A::@getter::foo
          setter: <testLibrary>::@extension::A::@setter::foo
      getters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@extension::A::@getter::foo
          firstFragment: #F4
          returnType: int
          variable: <testLibrary>::@extension::A::@field::foo
      setters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@extension::A::@setter::foo
          firstFragment: #F5
          formalParameters
            #E0 requiredPositional value
              firstFragment: #F8
              type: int
          returnType: void
          variable: <testLibrary>::@extension::A::@field::foo
''');
  }

  test_field_augmentation_chain_afterSetter() async {
    var library = await buildLibrary(r'''
extension A on int {
  static int foo = 0;
}

augment extension A {
  augment static set foo(int _) {}
}

augment extension A {
  augment static int foo = 2;
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          fields
            #F3 hasInitializer isOriginDeclaration isStatic foo (nameOffset:34) (firstTokenOffset:34) (offset:34)
              element: <testLibrary>::@extension::A::@field::foo
              inducedGetter: #F4
              inducedSetter: #F5
              nextFragment: #F6
          getters
            #F4 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
              element: <testLibrary>::@extension::A::@getter::foo
              inducingVariable: #F3
              nextFragment: #F7
          setters
            #F5 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
              element: <testLibrary>::@extension::A::@setter::foo
              inducingVariable: #F3
              formalParameters
                #F8 requiredPositional value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
                  element: <testLibrary>::@extension::A::@setter::foo::@formalParameter::value
                  nextFragment: #F9
              nextFragment: #F10
        #F2 isAugmentation extension A (nameOffset:64) (firstTokenOffset:46) (offset:64)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          nextFragment: #F11
          setters
            #F10 hasImplicitReturnType isAugmentation isComplete isOriginDeclaration isStatic foo (nameOffset:89) (firstTokenOffset:70) (offset:89)
              element: <testLibrary>::@extension::A::@setter::foo
              formalParameters
                #F9 requiredPositional isOriginDeclaration _ (nameOffset:97) (firstTokenOffset:93) (offset:97)
                  element: <testLibrary>::@extension::A::@setter::foo::@formalParameter::value
                  previousFragment: #F8
                  nextFragment: #F12
              previousFragment: #F5
              nextFragment: #F13
        #F11 isAugmentation extension A (nameOffset:124) (firstTokenOffset:106) (offset:124)
          element: <testLibrary>::@extension::A
          previousFragment: #F2
          fields
            #F6 hasInitializer isAugmentation isOriginDeclaration isStatic foo (nameOffset:149) (firstTokenOffset:149) (offset:149)
              element: <testLibrary>::@extension::A::@field::foo
              inducedGetter: #F7
              inducedSetter: #F13
              previousFragment: #F3
          getters
            #F7 isAugmentation isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:149)
              element: <testLibrary>::@extension::A::@getter::foo
              inducingVariable: #F6
              previousFragment: #F4
          setters
            #F13 isAugmentation isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:149)
              element: <testLibrary>::@extension::A::@setter::foo
              inducingVariable: #F6
              formalParameters
                #F12 requiredPositional value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:149)
                  element: <testLibrary>::@extension::A::@setter::foo::@formalParameter::value
                  previousFragment: #F9
              previousFragment: #F10
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        hasInitializer isOriginDeclaration isStatic foo
          reference: <testLibrary>::@extension::A::@field::foo
          firstFragment: #F3
          type: int
          getter: <testLibrary>::@extension::A::@getter::foo
          setter: <testLibrary>::@extension::A::@setter::foo
      getters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@extension::A::@getter::foo
          firstFragment: #F4
          returnType: int
          variable: <testLibrary>::@extension::A::@field::foo
      setters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@extension::A::@setter::foo
          firstFragment: #F5
          formalParameters
            #E0 requiredPositional value
              firstFragment: #F8
              type: int
          returnType: void
          variable: <testLibrary>::@extension::A::@field::foo
''');
  }

  test_field_augmentation_chain_differentType() async {
    var library = await buildLibrary(r'''
extension A on int {
  static int foo = 0;
}

augment extension A {
  augment static double foo = 1.2;
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          fields
            #F3 hasInitializer isOriginDeclaration isStatic foo (nameOffset:34) (firstTokenOffset:34) (offset:34)
              element: <testLibrary>::@extension::A::@field::foo
              inducedGetter: #F4
              inducedSetter: #F5
              nextFragment: #F6
          getters
            #F4 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
              element: <testLibrary>::@extension::A::@getter::foo
              inducingVariable: #F3
              nextFragment: #F7
          setters
            #F5 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
              element: <testLibrary>::@extension::A::@setter::foo
              inducingVariable: #F3
              formalParameters
                #F8 requiredPositional value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
                  element: <testLibrary>::@extension::A::@setter::foo::@formalParameter::value
                  nextFragment: #F9
              nextFragment: #F10
        #F2 isAugmentation extension A (nameOffset:64) (firstTokenOffset:46) (offset:64)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          fields
            #F6 hasInitializer isAugmentation isOriginDeclaration isStatic foo (nameOffset:92) (firstTokenOffset:92) (offset:92)
              element: <testLibrary>::@extension::A::@field::foo
              inducedGetter: #F7
              inducedSetter: #F10
              previousFragment: #F3
          getters
            #F7 isAugmentation isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:92)
              element: <testLibrary>::@extension::A::@getter::foo
              inducingVariable: #F6
              previousFragment: #F4
          setters
            #F10 isAugmentation isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:92)
              element: <testLibrary>::@extension::A::@setter::foo
              inducingVariable: #F6
              formalParameters
                #F9 requiredPositional value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:92)
                  element: <testLibrary>::@extension::A::@setter::foo::@formalParameter::value
                  previousFragment: #F8
              previousFragment: #F5
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        hasInitializer isOriginDeclaration isStatic foo
          reference: <testLibrary>::@extension::A::@field::foo
          firstFragment: #F3
          type: int
          getter: <testLibrary>::@extension::A::@getter::foo
          setter: <testLibrary>::@extension::A::@setter::foo
      getters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@extension::A::@getter::foo
          firstFragment: #F4
          returnType: int
          variable: <testLibrary>::@extension::A::@field::foo
      setters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@extension::A::@setter::foo
          firstFragment: #F5
          formalParameters
            #E0 requiredPositional value
              firstFragment: #F8
              type: int
          returnType: void
          variable: <testLibrary>::@extension::A::@field::foo
''');
  }

  test_field_augmentation_chain_fromGetter() async {
    var library = await buildLibrary(r'''
extension A on int {
  static int get foo => 0;
}

augment extension A {
  augment static int foo = 1;
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          fields
            #F3 isOriginGetterSetter isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: <testLibrary>::@extension::A::@field::foo
              nextFragment: #F4
          getters
            #F5 isComplete isOriginDeclaration isStatic foo (nameOffset:38) (firstTokenOffset:23) (offset:38)
              element: <testLibrary>::@extension::A::@getter::foo
              nextFragment: #F6
        #F2 isAugmentation extension A (nameOffset:69) (firstTokenOffset:51) (offset:69)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          fields
            #F4 hasInitializer isAugmentation isOriginDeclaration isStatic foo (nameOffset:94) (firstTokenOffset:94) (offset:94)
              element: <testLibrary>::@extension::A::@field::foo
              inducedGetter: #F6
              inducedSetter: #F7
              previousFragment: #F3
          getters
            #F6 isAugmentation isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:94)
              element: <testLibrary>::@extension::A::@getter::foo
              inducingVariable: #F4
              previousFragment: #F5
          setters
            #F7 isAugmentation isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:94)
              element: <testLibrary>::@extension::A::@setter::foo
              inducingVariable: #F4
              formalParameters
                #F8 requiredPositional value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:94)
                  element: <testLibrary>::@extension::A::@setter::foo::@formalParameter::value
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        hasInitializer isOriginGetterSetter isStatic foo
          reference: <testLibrary>::@extension::A::@field::foo
          firstFragment: #F3
          type: int
          getter: <testLibrary>::@extension::A::@getter::foo
          setter: <testLibrary>::@extension::A::@setter::foo
      getters
        isOriginDeclaration isStatic foo
          reference: <testLibrary>::@extension::A::@getter::foo
          firstFragment: #F5
          returnType: int
          variable: <testLibrary>::@extension::A::@field::foo
      setters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@extension::A::@setter::foo
          firstFragment: #F7
          formalParameters
            #E0 requiredPositional value
              firstFragment: #F8
              type: int
          returnType: void
          variable: <testLibrary>::@extension::A::@field::foo
''');
  }

  test_field_augmentation_chain_twoDeclarations() async {
    var library = await buildLibrary(r'''
extension A on int {
  static int foo = 0;
}

augment extension A {
  augment static int foo = 1;
}

augment extension A {
  augment static int foo = 2;
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          fields
            #F3 hasInitializer isOriginDeclaration isStatic foo (nameOffset:34) (firstTokenOffset:34) (offset:34)
              element: <testLibrary>::@extension::A::@field::foo
              inducedGetter: #F4
              inducedSetter: #F5
              nextFragment: #F6
          getters
            #F4 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
              element: <testLibrary>::@extension::A::@getter::foo
              inducingVariable: #F3
              nextFragment: #F7
          setters
            #F5 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
              element: <testLibrary>::@extension::A::@setter::foo
              inducingVariable: #F3
              formalParameters
                #F8 requiredPositional value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
                  element: <testLibrary>::@extension::A::@setter::foo::@formalParameter::value
                  nextFragment: #F9
              nextFragment: #F10
        #F2 isAugmentation extension A (nameOffset:64) (firstTokenOffset:46) (offset:64)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          nextFragment: #F11
          fields
            #F6 hasInitializer isAugmentation isOriginDeclaration isStatic foo (nameOffset:89) (firstTokenOffset:89) (offset:89)
              element: <testLibrary>::@extension::A::@field::foo
              inducedGetter: #F7
              inducedSetter: #F10
              previousFragment: #F3
              nextFragment: #F12
          getters
            #F7 isAugmentation isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:89)
              element: <testLibrary>::@extension::A::@getter::foo
              inducingVariable: #F6
              previousFragment: #F4
              nextFragment: #F13
          setters
            #F10 isAugmentation isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:89)
              element: <testLibrary>::@extension::A::@setter::foo
              inducingVariable: #F6
              formalParameters
                #F9 requiredPositional value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:89)
                  element: <testLibrary>::@extension::A::@setter::foo::@formalParameter::value
                  previousFragment: #F8
                  nextFragment: #F14
              previousFragment: #F5
              nextFragment: #F15
        #F11 isAugmentation extension A (nameOffset:119) (firstTokenOffset:101) (offset:119)
          element: <testLibrary>::@extension::A
          previousFragment: #F2
          fields
            #F12 hasInitializer isAugmentation isOriginDeclaration isStatic foo (nameOffset:144) (firstTokenOffset:144) (offset:144)
              element: <testLibrary>::@extension::A::@field::foo
              inducedGetter: #F13
              inducedSetter: #F15
              previousFragment: #F6
          getters
            #F13 isAugmentation isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:144)
              element: <testLibrary>::@extension::A::@getter::foo
              inducingVariable: #F12
              previousFragment: #F7
          setters
            #F15 isAugmentation isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:144)
              element: <testLibrary>::@extension::A::@setter::foo
              inducingVariable: #F12
              formalParameters
                #F14 requiredPositional value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:144)
                  element: <testLibrary>::@extension::A::@setter::foo::@formalParameter::value
                  previousFragment: #F9
              previousFragment: #F10
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        hasInitializer isOriginDeclaration isStatic foo
          reference: <testLibrary>::@extension::A::@field::foo
          firstFragment: #F3
          type: int
          getter: <testLibrary>::@extension::A::@getter::foo
          setter: <testLibrary>::@extension::A::@setter::foo
      getters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@extension::A::@getter::foo
          firstFragment: #F4
          returnType: int
          variable: <testLibrary>::@extension::A::@field::foo
      setters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@extension::A::@setter::foo
          firstFragment: #F5
          formalParameters
            #E0 requiredPositional value
              firstFragment: #F8
              type: int
          returnType: void
          variable: <testLibrary>::@extension::A::@field::foo
''');
  }

  test_field_static_const_inferredType() async {
    var library = await buildLibrary(r'''
extension E on int {
  static const x = 0;
}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
          fields
            #F2 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:36) (firstTokenOffset:36) (offset:36)
              element: <testLibrary>::@extension::E::@field::x
              constantInitializer2: expression_0
                IntegerLiteral
                  literal: 0 @40
                  staticType: int
              inducedGetter: #F3
          getters
            #F3 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:36)
              element: <testLibrary>::@extension::E::@getter::x
              inducingVariable: #F2
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer x
          reference: <testLibrary>::@extension::E::@field::x
          firstFragment: #F2
          type: int
          constantInitializer2: expression_0
          getter: <testLibrary>::@extension::E::@getter::x
      getters
        isOriginVariable isStatic x
          reference: <testLibrary>::@extension::E::@getter::x
          firstFragment: #F3
          returnType: int
          variable: <testLibrary>::@extension::E::@field::x
''');
  }

  test_getter_augmentation_add() async {
    var library = await buildLibrary(r'''
extension A on int {
  int get foo1 => 0;
}

augment extension A {
  int get foo2 => 0;
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          fields
            #F3 isOriginGetterSetter foo1 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: <testLibrary>::@extension::A::@field::foo1
          getters
            #F4 isComplete isOriginDeclaration foo1 (nameOffset:31) (firstTokenOffset:23) (offset:31)
              element: <testLibrary>::@extension::A::@getter::foo1
        #F2 isAugmentation extension A (nameOffset:63) (firstTokenOffset:45) (offset:63)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          fields
            #F5 isOriginGetterSetter foo2 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:63)
              element: <testLibrary>::@extension::A::@field::foo2
          getters
            #F6 isComplete isOriginDeclaration foo2 (nameOffset:77) (firstTokenOffset:69) (offset:77)
              element: <testLibrary>::@extension::A::@getter::foo2
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        isOriginGetterSetter foo1
          reference: <testLibrary>::@extension::A::@field::foo1
          firstFragment: #F3
          type: int
          getter: <testLibrary>::@extension::A::@getter::foo1
        isOriginGetterSetter foo2
          reference: <testLibrary>::@extension::A::@field::foo2
          firstFragment: #F5
          type: int
          getter: <testLibrary>::@extension::A::@getter::foo2
      getters
        isOriginDeclaration foo1
          reference: <testLibrary>::@extension::A::@getter::foo1
          firstFragment: #F4
          returnType: int
          variable: <testLibrary>::@extension::A::@field::foo1
        isOriginDeclaration foo2
          reference: <testLibrary>::@extension::A::@getter::foo2
          firstFragment: #F6
          returnType: int
          variable: <testLibrary>::@extension::A::@field::foo2
''');
  }

  test_getter_augmentation_add_generic() async {
    var library = await buildLibrary(r'''
extension A<T> on int {
  T get foo1;
}

augment extension A<T> {
  T get foo2;
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          typeParameters
            #F3 T (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: #E0 T
              nextFragment: #F4
          fields
            #F5 isOriginGetterSetter foo1 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: <testLibrary>::@extension::A::@field::foo1
          getters
            #F6 isAbstract isOriginDeclaration foo1 (nameOffset:32) (firstTokenOffset:26) (offset:32)
              element: <testLibrary>::@extension::A::@getter::foo1
        #F2 isAugmentation extension A (nameOffset:59) (firstTokenOffset:41) (offset:59)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          typeParameters
            #F4 T (nameOffset:61) (firstTokenOffset:61) (offset:61)
              element: #E0 T
              previousFragment: #F3
          fields
            #F7 isOriginGetterSetter foo2 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:59)
              element: <testLibrary>::@extension::A::@field::foo2
          getters
            #F8 isAbstract isOriginDeclaration foo2 (nameOffset:74) (firstTokenOffset:68) (offset:74)
              element: <testLibrary>::@extension::A::@getter::foo2
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F3
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        hasEnclosingTypeParameterReference isOriginGetterSetter foo1
          reference: <testLibrary>::@extension::A::@field::foo1
          firstFragment: #F5
          type: T
          getter: <testLibrary>::@extension::A::@getter::foo1
        hasEnclosingTypeParameterReference isOriginGetterSetter foo2
          reference: <testLibrary>::@extension::A::@field::foo2
          firstFragment: #F7
          type: T
          getter: <testLibrary>::@extension::A::@getter::foo2
      getters
        hasEnclosingTypeParameterReference isOriginDeclaration foo1
          reference: <testLibrary>::@extension::A::@getter::foo1
          firstFragment: #F6
          returnType: T
          variable: <testLibrary>::@extension::A::@field::foo1
        hasEnclosingTypeParameterReference isOriginDeclaration foo2
          reference: <testLibrary>::@extension::A::@getter::foo2
          firstFragment: #F8
          returnType: T
          variable: <testLibrary>::@extension::A::@field::foo2
''');
  }

  test_getter_augmentation_chain() async {
    var library = await buildLibrary(r'''
extension A on int {
  int get foo1 => 0;
  int get foo2 => 0;
}

augment extension A {
  augment int get foo1 => 0;
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          fields
            #F3 isOriginGetterSetter foo1 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: <testLibrary>::@extension::A::@field::foo1
            #F4 isOriginGetterSetter foo2 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: <testLibrary>::@extension::A::@field::foo2
          getters
            #F5 isComplete isOriginDeclaration foo1 (nameOffset:31) (firstTokenOffset:23) (offset:31)
              element: <testLibrary>::@extension::A::@getter::foo1
              nextFragment: #F6
            #F7 isComplete isOriginDeclaration foo2 (nameOffset:52) (firstTokenOffset:44) (offset:52)
              element: <testLibrary>::@extension::A::@getter::foo2
        #F2 isAugmentation extension A (nameOffset:84) (firstTokenOffset:66) (offset:84)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          getters
            #F6 isAugmentation isComplete isOriginDeclaration foo1 (nameOffset:106) (firstTokenOffset:90) (offset:106)
              element: <testLibrary>::@extension::A::@getter::foo1
              previousFragment: #F5
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        isOriginGetterSetter foo1
          reference: <testLibrary>::@extension::A::@field::foo1
          firstFragment: #F3
          type: int
          getter: <testLibrary>::@extension::A::@getter::foo1
        isOriginGetterSetter foo2
          reference: <testLibrary>::@extension::A::@field::foo2
          firstFragment: #F4
          type: int
          getter: <testLibrary>::@extension::A::@getter::foo2
      getters
        isOriginDeclaration foo1
          reference: <testLibrary>::@extension::A::@getter::foo1
          firstFragment: #F5
          returnType: int
          variable: <testLibrary>::@extension::A::@field::foo1
        isOriginDeclaration foo2
          reference: <testLibrary>::@extension::A::@getter::foo2
          firstFragment: #F7
          returnType: int
          variable: <testLibrary>::@extension::A::@field::foo2
''');
  }

  test_getter_augmentation_chain_fromField() async {
    var library = await buildLibrary(r'''
extension A on int {
  static int foo = 0;
}

augment extension A {
  augment static int get foo => 0;
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          fields
            #F3 hasInitializer isOriginDeclaration isStatic foo (nameOffset:34) (firstTokenOffset:34) (offset:34)
              element: <testLibrary>::@extension::A::@field::foo
              inducedGetter: #F4
              inducedSetter: #F5
          getters
            #F4 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
              element: <testLibrary>::@extension::A::@getter::foo
              inducingVariable: #F3
              nextFragment: #F6
          setters
            #F5 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
              element: <testLibrary>::@extension::A::@setter::foo
              inducingVariable: #F3
              formalParameters
                #F7 requiredPositional value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
                  element: <testLibrary>::@extension::A::@setter::foo::@formalParameter::value
        #F2 isAugmentation extension A (nameOffset:64) (firstTokenOffset:46) (offset:64)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          getters
            #F6 isAugmentation isComplete isOriginDeclaration isStatic foo (nameOffset:93) (firstTokenOffset:70) (offset:93)
              element: <testLibrary>::@extension::A::@getter::foo
              previousFragment: #F4
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        hasInitializer isOriginDeclaration isStatic foo
          reference: <testLibrary>::@extension::A::@field::foo
          firstFragment: #F3
          type: int
          getter: <testLibrary>::@extension::A::@getter::foo
          setter: <testLibrary>::@extension::A::@setter::foo
      getters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@extension::A::@getter::foo
          firstFragment: #F4
          returnType: int
          variable: <testLibrary>::@extension::A::@field::foo
      setters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@extension::A::@setter::foo
          firstFragment: #F5
          formalParameters
            #E0 requiredPositional value
              firstFragment: #F7
              type: int
          returnType: void
          variable: <testLibrary>::@extension::A::@field::foo
''');
  }

  test_getter_augmentation_chain_fromField_twoDeclarations() async {
    var library = await buildLibrary(r'''
extension A on int {
  static int foo = 0;
}

augment extension A {
  augment static int get foo => 0;
}

augment extension A {
  augment static int get foo => 0;
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          fields
            #F3 hasInitializer isOriginDeclaration isStatic foo (nameOffset:34) (firstTokenOffset:34) (offset:34)
              element: <testLibrary>::@extension::A::@field::foo
              inducedGetter: #F4
              inducedSetter: #F5
          getters
            #F4 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
              element: <testLibrary>::@extension::A::@getter::foo
              inducingVariable: #F3
              nextFragment: #F6
          setters
            #F5 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
              element: <testLibrary>::@extension::A::@setter::foo
              inducingVariable: #F3
              formalParameters
                #F7 requiredPositional value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
                  element: <testLibrary>::@extension::A::@setter::foo::@formalParameter::value
        #F2 isAugmentation extension A (nameOffset:64) (firstTokenOffset:46) (offset:64)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          nextFragment: #F8
          getters
            #F6 isAugmentation isComplete isOriginDeclaration isStatic foo (nameOffset:93) (firstTokenOffset:70) (offset:93)
              element: <testLibrary>::@extension::A::@getter::foo
              previousFragment: #F4
              nextFragment: #F9
        #F8 isAugmentation extension A (nameOffset:124) (firstTokenOffset:106) (offset:124)
          element: <testLibrary>::@extension::A
          previousFragment: #F2
          getters
            #F9 isAugmentation isComplete isOriginDeclaration isStatic foo (nameOffset:153) (firstTokenOffset:130) (offset:153)
              element: <testLibrary>::@extension::A::@getter::foo
              previousFragment: #F6
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        hasInitializer isOriginDeclaration isStatic foo
          reference: <testLibrary>::@extension::A::@field::foo
          firstFragment: #F3
          type: int
          getter: <testLibrary>::@extension::A::@getter::foo
          setter: <testLibrary>::@extension::A::@setter::foo
      getters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@extension::A::@getter::foo
          firstFragment: #F4
          returnType: int
          variable: <testLibrary>::@extension::A::@field::foo
      setters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@extension::A::@setter::foo
          firstFragment: #F5
          formalParameters
            #E0 requiredPositional value
              firstFragment: #F7
              type: int
          returnType: void
          variable: <testLibrary>::@extension::A::@field::foo
''');
  }

  test_getter_augmentation_chain_twoDeclarations() async {
    var library = await buildLibrary(r'''
extension A on int {
  int get foo => 0;
}

augment extension A {
  augment int get foo => 0;
}

augment extension A {
  augment int get foo => 0;
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          fields
            #F3 isOriginGetterSetter foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: <testLibrary>::@extension::A::@field::foo
          getters
            #F4 isComplete isOriginDeclaration foo (nameOffset:31) (firstTokenOffset:23) (offset:31)
              element: <testLibrary>::@extension::A::@getter::foo
              nextFragment: #F5
        #F2 isAugmentation extension A (nameOffset:62) (firstTokenOffset:44) (offset:62)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          nextFragment: #F6
          getters
            #F5 isAugmentation isComplete isOriginDeclaration foo (nameOffset:84) (firstTokenOffset:68) (offset:84)
              element: <testLibrary>::@extension::A::@getter::foo
              previousFragment: #F4
              nextFragment: #F7
        #F6 isAugmentation extension A (nameOffset:115) (firstTokenOffset:97) (offset:115)
          element: <testLibrary>::@extension::A
          previousFragment: #F2
          getters
            #F7 isAugmentation isComplete isOriginDeclaration foo (nameOffset:137) (firstTokenOffset:121) (offset:137)
              element: <testLibrary>::@extension::A::@getter::foo
              previousFragment: #F5
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        isOriginGetterSetter foo
          reference: <testLibrary>::@extension::A::@field::foo
          firstFragment: #F3
          type: int
          getter: <testLibrary>::@extension::A::@getter::foo
      getters
        isOriginDeclaration foo
          reference: <testLibrary>::@extension::A::@getter::foo
          firstFragment: #F4
          returnType: int
          variable: <testLibrary>::@extension::A::@field::foo
''');
  }

  test_getter_nonSynthetic() async {
    var library = await buildLibrary(r'''
extension E on int {
  int get foo => 0;
}
''');
    configuration.withNonSynthetic = true;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
          fields
            #F2 isOriginGetterSetter foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: <testLibrary>::@extension::E::@field::foo
          getters
            #F3 isComplete isOriginDeclaration foo (nameOffset:31) (firstTokenOffset:23) (offset:31)
              element: <testLibrary>::@extension::E::@getter::foo
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        isOriginGetterSetter foo
          reference: <testLibrary>::@extension::E::@field::foo
          firstFragment: #F2
          type: int
          getter: <testLibrary>::@extension::E::@getter::foo
      getters
        isOriginDeclaration foo
          reference: <testLibrary>::@extension::E::@getter::foo
          firstFragment: #F3
          returnType: int
          variable: <testLibrary>::@extension::E::@field::foo
''');
  }

  test_getter_ofGeneric_refEnclosingTypeParameter_false() async {
    var library = await buildLibrary(r'''
extension E<T> on List<T> {
  int get foo {}
}
''');
    configuration.withConstructors = false;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
          typeParameters
            #F2 T (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: #E0 T
          fields
            #F3 isOriginGetterSetter foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: <testLibrary>::@extension::E::@field::foo
          getters
            #F4 isComplete isOriginDeclaration foo (nameOffset:38) (firstTokenOffset:30) (offset:38)
              element: <testLibrary>::@extension::E::@getter::foo
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      extendedType: List<T>
      onDeclaration: dart:core::@class::List
      fields
        isOriginGetterSetter foo
          reference: <testLibrary>::@extension::E::@field::foo
          firstFragment: #F3
          type: int
          getter: <testLibrary>::@extension::E::@getter::foo
      getters
        isOriginDeclaration foo
          reference: <testLibrary>::@extension::E::@getter::foo
          firstFragment: #F4
          returnType: int
          variable: <testLibrary>::@extension::E::@field::foo
''');
  }

  test_getter_ofGeneric_refEnclosingTypeParameter_true() async {
    var library = await buildLibrary(r'''
extension E<T> on List<T> {
  T get foo {}
}
''');
    configuration.withConstructors = false;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
          typeParameters
            #F2 T (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: #E0 T
          fields
            #F3 isOriginGetterSetter foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: <testLibrary>::@extension::E::@field::foo
          getters
            #F4 isComplete isOriginDeclaration foo (nameOffset:36) (firstTokenOffset:30) (offset:36)
              element: <testLibrary>::@extension::E::@getter::foo
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      extendedType: List<T>
      onDeclaration: dart:core::@class::List
      fields
        hasEnclosingTypeParameterReference isOriginGetterSetter foo
          reference: <testLibrary>::@extension::E::@field::foo
          firstFragment: #F3
          type: T
          getter: <testLibrary>::@extension::E::@getter::foo
      getters
        hasEnclosingTypeParameterReference isOriginDeclaration foo
          reference: <testLibrary>::@extension::E::@getter::foo
          firstFragment: #F4
          returnType: T
          variable: <testLibrary>::@extension::E::@field::foo
''');
  }

  test_method() async {
    var library = await buildLibrary(r'''
extension E on int {
  void foo() {}
}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
          methods
            #F2 isComplete isOriginDeclaration foo (nameOffset:28) (firstTokenOffset:23) (offset:28)
              element: <testLibrary>::@extension::E::@method::foo
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      methods
        isOriginDeclaration foo
          reference: <testLibrary>::@extension::E::@method::foo
          firstFragment: #F2
          returnType: void
''');
  }

  test_method_augmentation_add() async {
    var library = await buildLibrary(r'''
extension A on int {
  void foo() {}
}

augment extension A {
  void bar() {}
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          methods
            #F3 isComplete isOriginDeclaration foo (nameOffset:28) (firstTokenOffset:23) (offset:28)
              element: <testLibrary>::@extension::A::@method::foo
        #F2 isAugmentation extension A (nameOffset:58) (firstTokenOffset:40) (offset:58)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          methods
            #F4 isComplete isOriginDeclaration bar (nameOffset:69) (firstTokenOffset:64) (offset:69)
              element: <testLibrary>::@extension::A::@method::bar
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      methods
        isOriginDeclaration foo
          reference: <testLibrary>::@extension::A::@method::foo
          firstFragment: #F3
          returnType: void
        isOriginDeclaration bar
          reference: <testLibrary>::@extension::A::@method::bar
          firstFragment: #F4
          returnType: void
''');
  }

  test_method_augmentation_add_generic() async {
    var library = await buildLibrary(r'''
extension A<T> on int {
  T foo() => throw 0;
}

augment extension A<T> {
  T bar() => throw 0;
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          typeParameters
            #F3 T (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: #E0 T
              nextFragment: #F4
          methods
            #F5 isComplete isOriginDeclaration foo (nameOffset:28) (firstTokenOffset:26) (offset:28)
              element: <testLibrary>::@extension::A::@method::foo
        #F2 isAugmentation extension A (nameOffset:67) (firstTokenOffset:49) (offset:67)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          typeParameters
            #F4 T (nameOffset:69) (firstTokenOffset:69) (offset:69)
              element: #E0 T
              previousFragment: #F3
          methods
            #F6 isComplete isOriginDeclaration bar (nameOffset:78) (firstTokenOffset:76) (offset:78)
              element: <testLibrary>::@extension::A::@method::bar
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F3
      extendedType: int
      onDeclaration: dart:core::@class::int
      methods
        hasEnclosingTypeParameterReference isOriginDeclaration foo
          reference: <testLibrary>::@extension::A::@method::foo
          firstFragment: #F5
          returnType: T
        hasEnclosingTypeParameterReference isOriginDeclaration bar
          reference: <testLibrary>::@extension::A::@method::bar
          firstFragment: #F6
          returnType: T
''');
  }

  test_method_augmentation_chain() async {
    var library = await buildLibrary(r'''
extension A on int {
  void foo1() {}
  void foo2() {}
}

augment extension A {
  augment void foo1() {}
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          methods
            #F3 isComplete isOriginDeclaration foo1 (nameOffset:28) (firstTokenOffset:23) (offset:28)
              element: <testLibrary>::@extension::A::@method::foo1
              nextFragment: #F4
            #F5 isComplete isOriginDeclaration foo2 (nameOffset:45) (firstTokenOffset:40) (offset:45)
              element: <testLibrary>::@extension::A::@method::foo2
        #F2 isAugmentation extension A (nameOffset:76) (firstTokenOffset:58) (offset:76)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          methods
            #F4 isAugmentation isComplete isOriginDeclaration foo1 (nameOffset:95) (firstTokenOffset:82) (offset:95)
              element: <testLibrary>::@extension::A::@method::foo1
              previousFragment: #F3
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      methods
        isOriginDeclaration foo1
          reference: <testLibrary>::@extension::A::@method::foo1
          firstFragment: #F3
          returnType: void
        isOriginDeclaration foo2
          reference: <testLibrary>::@extension::A::@method::foo2
          firstFragment: #F5
          returnType: void
''');
  }

  test_method_augmentation_chain_enclosingTypeParameters_countMismatch() async {
    var library = await buildLibrary(r'''
extension A on int {
  void foo() {}
  void bar() {}
}

augment extension A<T> {
  augment void foo() {}
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          typeParameters
            #F3 isOriginOtherFragmentOfEnclosing T (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: #E0 T
              nextFragment: #F4
          methods
            #F5 isComplete isOriginDeclaration foo (nameOffset:28) (firstTokenOffset:23) (offset:28)
              element: <testLibrary>::@extension::A::@method::foo
              nextFragment: #F6
            #F7 isComplete isOriginDeclaration bar (nameOffset:44) (firstTokenOffset:39) (offset:44)
              element: <testLibrary>::@extension::A::@method::bar
        #F2 isAugmentation extension A (nameOffset:74) (firstTokenOffset:56) (offset:74)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          typeParameters
            #F4 T (nameOffset:76) (firstTokenOffset:76) (offset:76)
              element: #E0 T
              previousFragment: #F3
          methods
            #F6 isAugmentation isComplete isOriginDeclaration foo (nameOffset:96) (firstTokenOffset:83) (offset:96)
              element: <testLibrary>::@extension::A::@method::foo
              previousFragment: #F5
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      methods
        isOriginDeclaration foo
          reference: <testLibrary>::@extension::A::@method::foo
          firstFragment: #F5
          returnType: void
        isOriginDeclaration bar
          reference: <testLibrary>::@extension::A::@method::bar
          firstFragment: #F7
          returnType: void
''');
  }

  test_method_augmentation_chain_generic() async {
    var library = await buildLibrary(r'''
extension A<T> on int {
  T foo() => throw 0;
}

augment extension A<T> {
  augment T foo() => throw 0;
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          typeParameters
            #F3 T (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: #E0 T
              nextFragment: #F4
          methods
            #F5 isComplete isOriginDeclaration foo (nameOffset:28) (firstTokenOffset:26) (offset:28)
              element: <testLibrary>::@extension::A::@method::foo
              nextFragment: #F6
        #F2 isAugmentation extension A (nameOffset:67) (firstTokenOffset:49) (offset:67)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          typeParameters
            #F4 T (nameOffset:69) (firstTokenOffset:69) (offset:69)
              element: #E0 T
              previousFragment: #F3
          methods
            #F6 isAugmentation isComplete isOriginDeclaration foo (nameOffset:86) (firstTokenOffset:76) (offset:86)
              element: <testLibrary>::@extension::A::@method::foo
              previousFragment: #F5
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F3
      extendedType: int
      onDeclaration: dart:core::@class::int
      methods
        hasEnclosingTypeParameterReference isOriginDeclaration foo
          reference: <testLibrary>::@extension::A::@method::foo
          firstFragment: #F5
          returnType: T
''');
  }

  test_method_augmentation_chain_twoDeclarations() async {
    var library = await buildLibrary(r'''
extension A on int {
  void foo() {}
}

augment extension A {
  augment void foo() {}
}

augment extension A {
  augment void foo() {}
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          methods
            #F3 isComplete isOriginDeclaration foo (nameOffset:28) (firstTokenOffset:23) (offset:28)
              element: <testLibrary>::@extension::A::@method::foo
              nextFragment: #F4
        #F2 isAugmentation extension A (nameOffset:58) (firstTokenOffset:40) (offset:58)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          nextFragment: #F5
          methods
            #F4 isAugmentation isComplete isOriginDeclaration foo (nameOffset:77) (firstTokenOffset:64) (offset:77)
              element: <testLibrary>::@extension::A::@method::foo
              previousFragment: #F3
              nextFragment: #F6
        #F5 isAugmentation extension A (nameOffset:107) (firstTokenOffset:89) (offset:107)
          element: <testLibrary>::@extension::A
          previousFragment: #F2
          methods
            #F6 isAugmentation isComplete isOriginDeclaration foo (nameOffset:126) (firstTokenOffset:113) (offset:126)
              element: <testLibrary>::@extension::A::@method::foo
              previousFragment: #F4
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      methods
        isOriginDeclaration foo
          reference: <testLibrary>::@extension::A::@method::foo
          firstFragment: #F3
          returnType: void
''');
  }

  test_method_augmentation_chain_typeParameters_count_112() async {
    var library = await buildLibrary(r'''
extension A on int {
  void foo<T>() {}
}
augment extension A {
  augment void foo<T>() {}
}
augment extension A {
  augment void foo<T, U>() {}
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          methods
            #F3 isComplete isOriginDeclaration foo (nameOffset:28) (firstTokenOffset:23) (offset:28)
              element: <testLibrary>::@extension::A::@method::foo
              nextFragment: #F4
              typeParameters
                #F5 T (nameOffset:32) (firstTokenOffset:32) (offset:32)
                  element: #E0 T
                  nextFragment: #F6
                #F7 isOriginOtherFragmentOfEnclosing U (nameOffset:<null>) (firstTokenOffset:<null>) (offset:28)
                  element: #E1 U
                  nextFragment: #F8
        #F2 isAugmentation extension A (nameOffset:60) (firstTokenOffset:42) (offset:60)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          nextFragment: #F9
          methods
            #F4 isAugmentation isComplete isOriginDeclaration foo (nameOffset:79) (firstTokenOffset:66) (offset:79)
              element: <testLibrary>::@extension::A::@method::foo
              previousFragment: #F3
              nextFragment: #F10
              typeParameters
                #F6 T (nameOffset:83) (firstTokenOffset:83) (offset:83)
                  element: #E0 T
                  previousFragment: #F5
                  nextFragment: #F11
                #F8 isOriginOtherFragmentOfEnclosing U (nameOffset:<null>) (firstTokenOffset:<null>) (offset:79)
                  element: #E1 U
                  previousFragment: #F7
                  nextFragment: #F12
        #F9 isAugmentation extension A (nameOffset:111) (firstTokenOffset:93) (offset:111)
          element: <testLibrary>::@extension::A
          previousFragment: #F2
          methods
            #F10 isAugmentation isComplete isOriginDeclaration foo (nameOffset:130) (firstTokenOffset:117) (offset:130)
              element: <testLibrary>::@extension::A::@method::foo
              previousFragment: #F4
              typeParameters
                #F11 T (nameOffset:134) (firstTokenOffset:134) (offset:134)
                  element: #E0 T
                  previousFragment: #F6
                #F12 U (nameOffset:137) (firstTokenOffset:137) (offset:137)
                  element: #E1 U
                  previousFragment: #F8
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      methods
        isOriginDeclaration foo
          reference: <testLibrary>::@extension::A::@method::foo
          firstFragment: #F3
          typeParameters
            #E0 T
              firstFragment: #F5
          returnType: void
''');
  }

  test_method_augmentation_chain_typeParameters_count_123() async {
    var library = await buildLibrary(r'''
extension A on int {
  void foo<T>() {}
}
augment extension A {
  augment void foo<T, U>() {}
}
augment extension A {
  augment void foo<T, U, V>() {}
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          methods
            #F3 isComplete isOriginDeclaration foo (nameOffset:28) (firstTokenOffset:23) (offset:28)
              element: <testLibrary>::@extension::A::@method::foo
              nextFragment: #F4
              typeParameters
                #F5 T (nameOffset:32) (firstTokenOffset:32) (offset:32)
                  element: #E0 T
                  nextFragment: #F6
                #F7 isOriginOtherFragmentOfEnclosing U (nameOffset:<null>) (firstTokenOffset:<null>) (offset:28)
                  element: #E1 U
                  nextFragment: #F8
                #F9 isOriginOtherFragmentOfEnclosing V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:28)
                  element: #E2 V
                  nextFragment: #F10
        #F2 isAugmentation extension A (nameOffset:60) (firstTokenOffset:42) (offset:60)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          nextFragment: #F11
          methods
            #F4 isAugmentation isComplete isOriginDeclaration foo (nameOffset:79) (firstTokenOffset:66) (offset:79)
              element: <testLibrary>::@extension::A::@method::foo
              previousFragment: #F3
              nextFragment: #F12
              typeParameters
                #F6 T (nameOffset:83) (firstTokenOffset:83) (offset:83)
                  element: #E0 T
                  previousFragment: #F5
                  nextFragment: #F13
                #F8 U (nameOffset:86) (firstTokenOffset:86) (offset:86)
                  element: #E1 U
                  previousFragment: #F7
                  nextFragment: #F14
                #F10 isOriginOtherFragmentOfEnclosing V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:79)
                  element: #E2 V
                  previousFragment: #F9
                  nextFragment: #F15
        #F11 isAugmentation extension A (nameOffset:114) (firstTokenOffset:96) (offset:114)
          element: <testLibrary>::@extension::A
          previousFragment: #F2
          methods
            #F12 isAugmentation isComplete isOriginDeclaration foo (nameOffset:133) (firstTokenOffset:120) (offset:133)
              element: <testLibrary>::@extension::A::@method::foo
              previousFragment: #F4
              typeParameters
                #F13 T (nameOffset:137) (firstTokenOffset:137) (offset:137)
                  element: #E0 T
                  previousFragment: #F6
                #F14 U (nameOffset:140) (firstTokenOffset:140) (offset:140)
                  element: #E1 U
                  previousFragment: #F8
                #F15 V (nameOffset:143) (firstTokenOffset:143) (offset:143)
                  element: #E2 V
                  previousFragment: #F10
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      methods
        isOriginDeclaration foo
          reference: <testLibrary>::@extension::A::@method::foo
          firstFragment: #F3
          typeParameters
            #E0 T
              firstFragment: #F5
          returnType: void
''');
  }

  test_method_augmentation_chain_typeParameters_count_211() async {
    var library = await buildLibrary(r'''
extension A on int {
  void foo<T, U>() {}
}
augment extension A {
  augment void foo<T>() {}
}
augment extension A {
  augment void foo<T>() {}
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          methods
            #F3 isComplete isOriginDeclaration foo (nameOffset:28) (firstTokenOffset:23) (offset:28)
              element: <testLibrary>::@extension::A::@method::foo
              nextFragment: #F4
              typeParameters
                #F5 T (nameOffset:32) (firstTokenOffset:32) (offset:32)
                  element: #E0 T
                  nextFragment: #F6
                #F7 U (nameOffset:35) (firstTokenOffset:35) (offset:35)
                  element: #E1 U
                  nextFragment: #F8
        #F2 isAugmentation extension A (nameOffset:63) (firstTokenOffset:45) (offset:63)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          nextFragment: #F9
          methods
            #F4 isAugmentation isComplete isOriginDeclaration foo (nameOffset:82) (firstTokenOffset:69) (offset:82)
              element: <testLibrary>::@extension::A::@method::foo
              previousFragment: #F3
              nextFragment: #F10
              typeParameters
                #F6 T (nameOffset:86) (firstTokenOffset:86) (offset:86)
                  element: #E0 T
                  previousFragment: #F5
                  nextFragment: #F11
                #F8 isOriginOtherFragmentOfEnclosing U (nameOffset:<null>) (firstTokenOffset:<null>) (offset:82)
                  element: #E1 U
                  previousFragment: #F7
                  nextFragment: #F12
        #F9 isAugmentation extension A (nameOffset:114) (firstTokenOffset:96) (offset:114)
          element: <testLibrary>::@extension::A
          previousFragment: #F2
          methods
            #F10 isAugmentation isComplete isOriginDeclaration foo (nameOffset:133) (firstTokenOffset:120) (offset:133)
              element: <testLibrary>::@extension::A::@method::foo
              previousFragment: #F4
              typeParameters
                #F11 T (nameOffset:137) (firstTokenOffset:137) (offset:137)
                  element: #E0 T
                  previousFragment: #F6
                #F12 isOriginOtherFragmentOfEnclosing U (nameOffset:<null>) (firstTokenOffset:<null>) (offset:133)
                  element: #E1 U
                  previousFragment: #F8
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      methods
        isOriginDeclaration foo
          reference: <testLibrary>::@extension::A::@method::foo
          firstFragment: #F3
          typeParameters
            #E0 T
              firstFragment: #F5
            #E1 U
              firstFragment: #F7
          returnType: void
''');
  }

  test_method_ofGeneric_refEnclosingTypeParameter_false() async {
    var library = await buildLibrary(r'''
extension E<T> on List<T> {
  void foo() {}
}
''');
    configuration.withConstructors = false;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
          typeParameters
            #F2 T (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: #E0 T
          methods
            #F3 isComplete isOriginDeclaration foo (nameOffset:35) (firstTokenOffset:30) (offset:35)
              element: <testLibrary>::@extension::E::@method::foo
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      extendedType: List<T>
      onDeclaration: dart:core::@class::List
      methods
        isOriginDeclaration foo
          reference: <testLibrary>::@extension::E::@method::foo
          firstFragment: #F3
          returnType: void
''');
  }

  test_method_ofGeneric_refEnclosingTypeParameter_true() async {
    var library = await buildLibrary(r'''
extension E<T> on List<T> {
  void foo(T _) {}
}
''');
    configuration.withConstructors = false;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
          typeParameters
            #F2 T (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: #E0 T
          methods
            #F3 isComplete isOriginDeclaration foo (nameOffset:35) (firstTokenOffset:30) (offset:35)
              element: <testLibrary>::@extension::E::@method::foo
              formalParameters
                #F4 requiredPositional isOriginDeclaration _ (nameOffset:41) (firstTokenOffset:39) (offset:41)
                  element: <testLibrary>::@extension::E::@method::foo::@formalParameter::_
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      extendedType: List<T>
      onDeclaration: dart:core::@class::List
      methods
        hasEnclosingTypeParameterReference isOriginDeclaration foo
          reference: <testLibrary>::@extension::E::@method::foo
          firstFragment: #F3
          formalParameters
            #E1 requiredPositional _
              firstFragment: #F4
              type: T
          returnType: void
''');
  }

  test_setter_augmentation_add() async {
    var library = await buildLibrary(r'''
extension A on int {
  set foo1(int _) {}
}

augment extension A {
  set foo2(int _) {}
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          fields
            #F3 isOriginGetterSetter foo1 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: <testLibrary>::@extension::A::@field::foo1
          setters
            #F4 hasImplicitReturnType isComplete isOriginDeclaration foo1 (nameOffset:27) (firstTokenOffset:23) (offset:27)
              element: <testLibrary>::@extension::A::@setter::foo1
              formalParameters
                #F5 requiredPositional isOriginDeclaration _ (nameOffset:36) (firstTokenOffset:32) (offset:36)
                  element: <testLibrary>::@extension::A::@setter::foo1::@formalParameter::_
        #F2 isAugmentation extension A (nameOffset:63) (firstTokenOffset:45) (offset:63)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          fields
            #F6 isOriginGetterSetter foo2 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:63)
              element: <testLibrary>::@extension::A::@field::foo2
          setters
            #F7 hasImplicitReturnType isComplete isOriginDeclaration foo2 (nameOffset:73) (firstTokenOffset:69) (offset:73)
              element: <testLibrary>::@extension::A::@setter::foo2
              formalParameters
                #F8 requiredPositional isOriginDeclaration _ (nameOffset:82) (firstTokenOffset:78) (offset:82)
                  element: <testLibrary>::@extension::A::@setter::foo2::@formalParameter::_
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        isOriginGetterSetter foo1
          reference: <testLibrary>::@extension::A::@field::foo1
          firstFragment: #F3
          type: int
          setter: <testLibrary>::@extension::A::@setter::foo1
        isOriginGetterSetter foo2
          reference: <testLibrary>::@extension::A::@field::foo2
          firstFragment: #F6
          type: int
          setter: <testLibrary>::@extension::A::@setter::foo2
      setters
        hasImplicitReturnType isOriginDeclaration foo1
          reference: <testLibrary>::@extension::A::@setter::foo1
          firstFragment: #F4
          formalParameters
            #E0 requiredPositional _
              firstFragment: #F5
              type: int
          returnType: void
          variable: <testLibrary>::@extension::A::@field::foo1
        hasImplicitReturnType isOriginDeclaration foo2
          reference: <testLibrary>::@extension::A::@setter::foo2
          firstFragment: #F7
          formalParameters
            #E1 requiredPositional _
              firstFragment: #F8
              type: int
          returnType: void
          variable: <testLibrary>::@extension::A::@field::foo2
''');
  }

  test_setter_augmentation_chain() async {
    var library = await buildLibrary(r'''
extension A on int {
  set foo1(int _) {}
  set foo2(int _) {}
}

augment extension A {
  augment set foo1(int _) {}
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          fields
            #F3 isOriginGetterSetter foo1 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: <testLibrary>::@extension::A::@field::foo1
            #F4 isOriginGetterSetter foo2 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: <testLibrary>::@extension::A::@field::foo2
          setters
            #F5 hasImplicitReturnType isComplete isOriginDeclaration foo1 (nameOffset:27) (firstTokenOffset:23) (offset:27)
              element: <testLibrary>::@extension::A::@setter::foo1
              formalParameters
                #F6 requiredPositional isOriginDeclaration _ (nameOffset:36) (firstTokenOffset:32) (offset:36)
                  element: <testLibrary>::@extension::A::@setter::foo1::@formalParameter::_
                  nextFragment: #F7
              nextFragment: #F8
            #F9 hasImplicitReturnType isComplete isOriginDeclaration foo2 (nameOffset:48) (firstTokenOffset:44) (offset:48)
              element: <testLibrary>::@extension::A::@setter::foo2
              formalParameters
                #F10 requiredPositional isOriginDeclaration _ (nameOffset:57) (firstTokenOffset:53) (offset:57)
                  element: <testLibrary>::@extension::A::@setter::foo2::@formalParameter::_
        #F2 isAugmentation extension A (nameOffset:84) (firstTokenOffset:66) (offset:84)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          setters
            #F8 hasImplicitReturnType isAugmentation isComplete isOriginDeclaration foo1 (nameOffset:102) (firstTokenOffset:90) (offset:102)
              element: <testLibrary>::@extension::A::@setter::foo1
              formalParameters
                #F7 requiredPositional isOriginDeclaration _ (nameOffset:111) (firstTokenOffset:107) (offset:111)
                  element: <testLibrary>::@extension::A::@setter::foo1::@formalParameter::_
                  previousFragment: #F6
              previousFragment: #F5
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        isOriginGetterSetter foo1
          reference: <testLibrary>::@extension::A::@field::foo1
          firstFragment: #F3
          type: int
          setter: <testLibrary>::@extension::A::@setter::foo1
        isOriginGetterSetter foo2
          reference: <testLibrary>::@extension::A::@field::foo2
          firstFragment: #F4
          type: int
          setter: <testLibrary>::@extension::A::@setter::foo2
      setters
        hasImplicitReturnType isOriginDeclaration foo1
          reference: <testLibrary>::@extension::A::@setter::foo1
          firstFragment: #F5
          formalParameters
            #E0 requiredPositional _
              firstFragment: #F6
              type: int
          returnType: void
          variable: <testLibrary>::@extension::A::@field::foo1
        hasImplicitReturnType isOriginDeclaration foo2
          reference: <testLibrary>::@extension::A::@setter::foo2
          firstFragment: #F9
          formalParameters
            #E1 requiredPositional _
              firstFragment: #F10
              type: int
          returnType: void
          variable: <testLibrary>::@extension::A::@field::foo2
''');
  }

  test_setter_augmentation_chain_fromField() async {
    var library = await buildLibrary(r'''
extension A on int {
  static int foo = 0;
}

augment extension A {
  augment static set foo(int _) {}
}
''');

    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension A (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::A
          nextFragment: #F2
          fields
            #F3 hasInitializer isOriginDeclaration isStatic foo (nameOffset:34) (firstTokenOffset:34) (offset:34)
              element: <testLibrary>::@extension::A::@field::foo
              inducedGetter: #F4
              inducedSetter: #F5
          getters
            #F4 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
              element: <testLibrary>::@extension::A::@getter::foo
              inducingVariable: #F3
          setters
            #F5 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
              element: <testLibrary>::@extension::A::@setter::foo
              inducingVariable: #F3
              formalParameters
                #F6 requiredPositional value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
                  element: <testLibrary>::@extension::A::@setter::foo::@formalParameter::value
                  nextFragment: #F7
              nextFragment: #F8
        #F2 isAugmentation extension A (nameOffset:64) (firstTokenOffset:46) (offset:64)
          element: <testLibrary>::@extension::A
          previousFragment: #F1
          setters
            #F8 hasImplicitReturnType isAugmentation isComplete isOriginDeclaration isStatic foo (nameOffset:89) (firstTokenOffset:70) (offset:89)
              element: <testLibrary>::@extension::A::@setter::foo
              formalParameters
                #F7 requiredPositional isOriginDeclaration _ (nameOffset:97) (firstTokenOffset:93) (offset:97)
                  element: <testLibrary>::@extension::A::@setter::foo::@formalParameter::value
                  previousFragment: #F6
              previousFragment: #F5
  extensions
    extension A
      reference: <testLibrary>::@extension::A
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        hasInitializer isOriginDeclaration isStatic foo
          reference: <testLibrary>::@extension::A::@field::foo
          firstFragment: #F3
          type: int
          getter: <testLibrary>::@extension::A::@getter::foo
          setter: <testLibrary>::@extension::A::@setter::foo
      getters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@extension::A::@getter::foo
          firstFragment: #F4
          returnType: int
          variable: <testLibrary>::@extension::A::@field::foo
      setters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@extension::A::@setter::foo
          firstFragment: #F5
          formalParameters
            #E0 requiredPositional value
              firstFragment: #F6
              type: int
          returnType: void
          variable: <testLibrary>::@extension::A::@field::foo
''');
  }

  test_setter_nonSynthetic() async {
    var library = await buildLibrary(r'''
extension E on int {
  set foo(int value) {}
}
''');
    configuration.withNonSynthetic = true;
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      extensions
        #F1 extension E (nameOffset:10) (firstTokenOffset:0) (offset:10)
          element: <testLibrary>::@extension::E
          fields
            #F2 isOriginGetterSetter foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: <testLibrary>::@extension::E::@field::foo
          setters
            #F3 hasImplicitReturnType isComplete isOriginDeclaration foo (nameOffset:27) (firstTokenOffset:23) (offset:27)
              element: <testLibrary>::@extension::E::@setter::foo
              formalParameters
                #F4 requiredPositional isOriginDeclaration value (nameOffset:35) (firstTokenOffset:31) (offset:35)
                  element: <testLibrary>::@extension::E::@setter::foo::@formalParameter::value
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      extendedType: int
      onDeclaration: dart:core::@class::int
      fields
        isOriginGetterSetter foo
          reference: <testLibrary>::@extension::E::@field::foo
          firstFragment: #F2
          type: int
          setter: <testLibrary>::@extension::E::@setter::foo
      setters
        hasImplicitReturnType isOriginDeclaration foo
          reference: <testLibrary>::@extension::E::@setter::foo
          firstFragment: #F3
          formalParameters
            #E0 requiredPositional value
              firstFragment: #F4
              type: int
          returnType: void
          variable: <testLibrary>::@extension::E::@field::foo
''');
  }
}

@reflectiveTest
class ExtensionElementTest_fromBytes extends ExtensionElementTest {
  @override
  bool get keepLinkingLibraries => false;
}

@reflectiveTest
class ExtensionElementTest_keepLinking extends ExtensionElementTest {
  @override
  bool get keepLinkingLibraries => true;
}
