// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../dart/resolution/node_text_expectations.dart';
import '../elements_base.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ConstElementTest_keepLinking);
    defineReflectiveTests(ConstElementTest_fromBytes);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

abstract class ConstElementTest extends ElementsBaseTest {
  test_const_asExpression() async {
    var library = await buildLibrary(r'''
const num a = 0;
const b = a as int;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:10) (firstTokenOffset:10) (offset:10)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            IntegerLiteral
              literal: 0 @14
              staticType: int
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:23) (firstTokenOffset:23) (offset:23)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_1
            AsExpression
              expression2: UnqualifiedNameExpression
                name: a @27
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@getter::a
                  type: num
                staticType: num
              expression(v1): SimpleIdentifier
                token: a @27
                element: <testLibrary>::@getter::a
                staticType: num
              asOperator: as @29
              type: NamedType
                name: int @32
                element: dart:core::@class::int
                type: int
              staticType: int
          inducedGetter: #F4
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:23)
          element: <testLibrary>::@getter::b
          inducingVariable: #F3
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: num
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F3
      type: int
      constantInitializer2: expression_1
      getter: <testLibrary>::@getter::b
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: num
      variable: <testLibrary>::@topLevelVariable::a
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F4
      returnType: int
      variable: <testLibrary>::@topLevelVariable::b
''');
  }

  test_const_assignmentExpression() async {
    var library = await buildLibrary(r'''
const a = 0;
const b = (a += 1);
const c = (a = 1);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            IntegerLiteral
              literal: 0 @10
              staticType: int
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:19) (firstTokenOffset:19) (offset:19)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_1
            ParenthesizedExpression
              leftParenthesis: ( @23
              expression2: CompoundAssignment
                target: UnqualifiedNameAssignmentTarget
                  name: a @24
                  read: GetterInvocationResolution
                    element: <testLibrary>::@getter::a
                    type: int
                  write: InvalidNamedWriteResolution
                    recoveryElement: <testLibrary>::@getter::a
                operator: += @26
                value: IntegerLiteral
                  literal: 1 @29
                  staticType: int
                binaryOperator: add
                element: dart:core::@class::num::@method::+
                operatorResultType: int
                staticType: int
              expression(v1): AssignmentExpression
                leftHandSide: SimpleIdentifier
                  token: a @24
                  element: <null>
                  staticType: null
                operator: += @26
                rightHandSide: IntegerLiteral
                  literal: 1 @29
                  staticType: int
                readElement: <testLibrary>::@getter::a
                readType: int
                writeElement: <testLibrary>::@getter::a
                writeType: InvalidType
                element: dart:core::@class::num::@method::+
                staticType: int
              rightParenthesis: ) @30
              staticType: int
          inducedGetter: #F4
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic c (nameOffset:39) (firstTokenOffset:39) (offset:39)
          element: <testLibrary>::@topLevelVariable::c
          constantInitializer2: expression_2
            ParenthesizedExpression
              leftParenthesis: ( @43
              expression2: DirectAssignment
                target: UnqualifiedNameAssignmentTarget
                  name: a @44
                  read: <null>
                  write: InvalidNamedWriteResolution
                    recoveryElement: <testLibrary>::@getter::a
                operator: = @46
                value: IntegerLiteral
                  literal: 1 @48
                  staticType: int
                staticType: int
              expression(v1): AssignmentExpression
                leftHandSide: SimpleIdentifier
                  token: a @44
                  element: <null>
                  staticType: null
                operator: = @46
                rightHandSide: IntegerLiteral
                  literal: 1 @48
                  staticType: int
                readElement: <null>
                readType: null
                writeElement: <testLibrary>::@getter::a
                writeType: InvalidType
                element: <null>
                staticType: int
              rightParenthesis: ) @49
              staticType: int
          inducedGetter: #F6
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:19)
          element: <testLibrary>::@getter::b
          inducingVariable: #F3
        #F6 isComplete isOriginVariable isStatic c (nameOffset:<null>) (firstTokenOffset:<null>) (offset:39)
          element: <testLibrary>::@getter::c
          inducingVariable: #F5
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F3
      type: int
      constantInitializer2: expression_1
      getter: <testLibrary>::@getter::b
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer c
      reference: <testLibrary>::@topLevelVariable::c
      firstFragment: #F5
      type: int
      constantInitializer2: expression_2
      getter: <testLibrary>::@getter::c
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::a
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F4
      returnType: int
      variable: <testLibrary>::@topLevelVariable::b
    isOriginVariable isStatic c
      reference: <testLibrary>::@getter::c
      firstFragment: #F6
      returnType: int
      variable: <testLibrary>::@topLevelVariable::c
''');
  }

  test_const_assignmentExpression_importPrefixed() async {
    newFile('$testPackageLibPath/a.dart', 'int x = 0;');
    var library = await buildLibrary('''
import 'a.dart' as p;
const a = (p.x += 1);
const b = (p.x = 2);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart as p (nameOffset:19) (firstTokenOffset:<null>) (offset:19)
      prefixes
        <testLibraryFragment>::@prefix::p
          fragments: @19
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:28) (firstTokenOffset:28) (offset:28)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            ParenthesizedExpression
              leftParenthesis: ( @32
              expression2: CompoundAssignment
                target: ImportPrefixedAssignmentTarget
                  importPrefix: ImportPrefixReference
                    name: p @33
                    period: . @34
                    element: <testLibraryFragment>::@prefix::p
                  name: x @35
                  read: GetterInvocationResolution
                    element: package:test/a.dart::@getter::x
                    type: int
                  write: SetterInvocationResolution
                    element: package:test/a.dart::@setter::x
                    acceptedType: int
                operator: += @37
                value: IntegerLiteral
                  literal: 1 @40
                  staticType: int
                binaryOperator: add
                element: dart:core::@class::num::@method::+
                operatorResultType: int
                staticType: int
              expression(v1): AssignmentExpression
                leftHandSide: PrefixedIdentifier
                  prefix: SimpleIdentifier
                    token: p @33
                    element: <testLibraryFragment>::@prefix::p
                    staticType: null
                  period: . @34
                  identifier: SimpleIdentifier
                    token: x @35
                    element: <null>
                    staticType: null
                  element: <null>
                  staticType: null
                operator: += @37
                rightHandSide: IntegerLiteral
                  literal: 1 @40
                  staticType: int
                readElement: package:test/a.dart::@getter::x
                readType: int
                writeElement: package:test/a.dart::@setter::x
                writeType: int
                element: dart:core::@class::num::@method::+
                staticType: int
              rightParenthesis: ) @41
              staticType: int
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:50) (firstTokenOffset:50) (offset:50)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_1
            ParenthesizedExpression
              leftParenthesis: ( @54
              expression2: DirectAssignment
                target: ImportPrefixedAssignmentTarget
                  importPrefix: ImportPrefixReference
                    name: p @55
                    period: . @56
                    element: <testLibraryFragment>::@prefix::p
                  name: x @57
                  read: <null>
                  write: SetterInvocationResolution
                    element: package:test/a.dart::@setter::x
                    acceptedType: int
                operator: = @59
                value: IntegerLiteral
                  literal: 2 @61
                  staticType: int
                staticType: int
              expression(v1): AssignmentExpression
                leftHandSide: PrefixedIdentifier
                  prefix: SimpleIdentifier
                    token: p @55
                    element: <testLibraryFragment>::@prefix::p
                    staticType: null
                  period: . @56
                  identifier: SimpleIdentifier
                    token: x @57
                    element: <null>
                    staticType: null
                  element: <null>
                  staticType: null
                operator: = @59
                rightHandSide: IntegerLiteral
                  literal: 2 @61
                  staticType: int
                readElement: <null>
                readType: null
                writeElement: package:test/a.dart::@setter::x
                writeType: int
                element: <null>
                staticType: int
              rightParenthesis: ) @62
              staticType: int
          inducedGetter: #F4
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:28)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:50)
          element: <testLibrary>::@getter::b
          inducingVariable: #F3
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F3
      type: int
      constantInitializer2: expression_1
      getter: <testLibrary>::@getter::b
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::a
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F4
      returnType: int
      variable: <testLibrary>::@topLevelVariable::b
''');
  }

  test_const_assignmentExpression_invalidTarget_direct() async {
    var library = await buildLibrary(r'''
const a = (0 = 1);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            ParenthesizedExpression
              leftParenthesis: ( @10
              expression2: DirectAssignment
                target: InvalidExpressionAssignmentTarget
                  expression: IntegerLiteral
                    literal: 0 @11
                    staticType: int
                  write: InvalidWriteResolution
                operator: = @13
                value: IntegerLiteral
                  literal: 1 @15
                  staticType: int
                staticType: int
              expression(v1): AssignmentExpression
                leftHandSide: IntegerLiteral
                  literal: 0 @11
                  staticType: int
                operator: = @13
                rightHandSide: IntegerLiteral
                  literal: 1 @15
                  staticType: int
                readElement: <null>
                readType: null
                writeElement: <null>
                writeType: InvalidType
                element: <null>
                staticType: int
              rightParenthesis: ) @16
              staticType: int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_assignmentExpression_invalidTarget_ifNull() async {
    var library = await buildLibrary(r'''
const a = (0 ??= 1);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            ParenthesizedExpression
              leftParenthesis: ( @10
              expression2: IfNullAssignment
                target: InvalidExpressionAssignmentTarget
                  expression: IntegerLiteral
                    literal: 0 @11
                    staticType: int
                  read: InvalidReadResolution
                  write: InvalidWriteResolution
                operator: ??= @13
                value: IntegerLiteral
                  literal: 1 @17
                  staticType: int
                staticType: int
              expression(v1): AssignmentExpression
                leftHandSide: IntegerLiteral
                  literal: 0 @11
                  staticType: int
                operator: ??= @13
                rightHandSide: IntegerLiteral
                  literal: 1 @17
                  staticType: int
                readElement: <null>
                readType: int
                writeElement: <null>
                writeType: InvalidType
                element: <null>
                staticType: int
              rightParenthesis: ) @18
              staticType: int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_cascadeExpression() async {
    var library = await buildLibrary(r'''
const a = 0
  ..isEven
  ..abs();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            CascadeExpression
              target2: IntegerLiteral
                literal: 0 @10
                staticType: int
              sections
                CascadeSection
                  operator: .. @14
                  body: CascadePropertyExtraction
                    name: isEven @16
                    resolution: GetterInvocationResolution
                      element: dart:core::@class::int::@getter::isEven
                      type: bool
                    staticType: bool
                CascadeSection
                  operator: .. @25
                  body: CascadeMethodInvocation
                    name: abs @27
                    argumentList: ArgumentList
                      leftParenthesis: ( @30
                      rightParenthesis: ) @31
                    resolution: ExecutableInvocationResolution
                      element: dart:core::@class::int::@method::abs
                      invokeType: int Function()
                      type: int
                    staticType: int
              cascadeSections
                PropertyAccess
                  operator: .. @14
                  propertyName: SimpleIdentifier
                    token: isEven @16
                    element: dart:core::@class::int::@getter::isEven
                    staticType: bool
                  staticType: bool
                MethodInvocation
                  operator: .. @25
                  methodName: SimpleIdentifier
                    token: abs @27
                    element: dart:core::@class::int::@method::abs
                    staticType: int Function()
                  argumentList: ArgumentList
                    leftParenthesis: ( @30
                    rightParenthesis: ) @31
                  staticInvokeType: int Function()
                  staticType: int
              staticType: int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_cascadeExpression_indexSections() async {
    var library = await buildLibrary(r'''
const a = <int>[0]
  ..[0]
  ..[0] = 1;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            CascadeExpression
              target2: ListLiteral
                typeArguments: TypeArgumentList
                  leftBracket: < @10
                  arguments
                    NamedType
                      name: int @11
                      element: dart:core::@class::int
                      type: int
                  rightBracket: > @14
                leftBracket: [ @15
                elements2
                  IntegerLiteral
                    literal: 0 @16
                    staticType: int
                rightBracket: ] @17
                staticType: List<int>
              sections
                CascadeSection
                  operator: .. @21
                  body: CascadeIndexExpression
                    leftBracket: [ @23
                    index: IntegerLiteral
                      literal: 0 @24
                      staticType: int
                    rightBracket: ] @25
                    resolution: MethodIndexReadResolution
                      element: SubstitutedMethodElementImpl
                        baseElement: dart:core::@class::List::@method::[]
                        substitution: {E: int}
                      type: int
                    staticType: int
                CascadeSection
                  operator: .. @29
                  body: DirectAssignment
                    target: CascadeIndexAssignmentTarget
                      leftBracket: [ @31
                      index: IntegerLiteral
                        literal: 0 @32
                        staticType: int
                      rightBracket: ] @33
                      read: <null>
                      write: MethodIndexWriteResolution
                        element: SubstitutedMethodElementImpl
                          baseElement: dart:core::@class::List::@method::[]=
                          substitution: {E: int}
                        acceptedType: int
                    operator: = @35
                    value: IntegerLiteral
                      literal: 1 @37
                      staticType: int
                    staticType: int
              cascadeSections
                IndexExpression
                  period: .. @21
                  leftBracket: [ @23
                  index: IntegerLiteral
                    literal: 0 @24
                    staticType: int
                  rightBracket: ] @25
                  element: SubstitutedMethodElementImpl
                    baseElement: dart:core::@class::List::@method::[]
                    substitution: {E: int}
                  staticType: int
                AssignmentExpression
                  leftHandSide: IndexExpression
                    period: .. @29
                    leftBracket: [ @31
                    index: IntegerLiteral
                      literal: 0 @32
                      staticType: int
                    rightBracket: ] @33
                    element: <null>
                    staticType: null
                  operator: = @35
                  rightHandSide: IntegerLiteral
                    literal: 1 @37
                    staticType: int
                  readElement: <null>
                  readType: null
                  writeElement: SubstitutedMethodElementImpl
                    baseElement: dart:core::@class::List::@method::[]=
                    substitution: {E: int}
                  writeType: int
                  element: <null>
                  staticType: int
              staticType: List<int>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: List<int>
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: List<int>
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_classField() async {
    var library = await buildLibrary(r'''
class C {
  static const int f1 = 1;
  static const int f2 = C.f1, f3 = C.f2;
}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          fields
            #F2 hasInitializer isConst isOriginDeclaration isStatic f1 (nameOffset:29) (firstTokenOffset:29) (offset:29)
              element: <testLibrary>::@class::C::@field::f1
              constantInitializer2: expression_0
                IntegerLiteral
                  literal: 1 @34
                  staticType: int
              inducedGetter: #F3
            #F4 hasInitializer isConst isOriginDeclaration isStatic f2 (nameOffset:56) (firstTokenOffset:56) (offset:56)
              element: <testLibrary>::@class::C::@field::f2
              constantInitializer2: expression_1
                ReceiverPropertyExtraction
                  receiver: StaticQualifier
                    name: C @61
                    element: <testLibrary>::@class::C
                  operator: . @62
                  name: f1 @63
                  resolution: GetterInvocationResolution
                    element: <testLibrary>::@class::C::@getter::f1
                    type: int
                  staticType: int
              constantInitializer: expression_2
                PrefixedIdentifier
                  prefix: SimpleIdentifier
                    token: C @61
                    element: <testLibrary>::@class::C
                    staticType: null
                  period: . @62
                  identifier: SimpleIdentifier
                    token: f1 @63
                    element: <testLibrary>::@class::C::@getter::f1
                    staticType: int
                  element: <testLibrary>::@class::C::@getter::f1
                  staticType: int
              inducedGetter: #F5
            #F6 hasInitializer isConst isOriginDeclaration isStatic f3 (nameOffset:67) (firstTokenOffset:67) (offset:67)
              element: <testLibrary>::@class::C::@field::f3
              constantInitializer2: expression_3
                ReceiverPropertyExtraction
                  receiver: StaticQualifier
                    name: C @72
                    element: <testLibrary>::@class::C
                  operator: . @73
                  name: f2 @74
                  resolution: GetterInvocationResolution
                    element: <testLibrary>::@class::C::@getter::f2
                    type: int
                  staticType: int
              constantInitializer: expression_4
                PrefixedIdentifier
                  prefix: SimpleIdentifier
                    token: C @72
                    element: <testLibrary>::@class::C
                    staticType: null
                  period: . @73
                  identifier: SimpleIdentifier
                    token: f2 @74
                    element: <testLibrary>::@class::C::@getter::f2
                    staticType: int
                  element: <testLibrary>::@class::C::@getter::f2
                  staticType: int
              inducedGetter: #F7
          constructors
            #F8 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
          getters
            #F3 isComplete isOriginVariable isStatic f1 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
              element: <testLibrary>::@class::C::@getter::f1
              inducingVariable: #F2
            #F5 isComplete isOriginVariable isStatic f2 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:56)
              element: <testLibrary>::@class::C::@getter::f2
              inducingVariable: #F4
            #F7 isComplete isOriginVariable isStatic f3 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:67)
              element: <testLibrary>::@class::C::@getter::f3
              inducingVariable: #F6
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      fields
        hasInitializer isConst isOriginDeclaration isStatic f1
          reference: <testLibrary>::@class::C::@field::f1
          firstFragment: #F2
          type: int
          constantInitializer2: expression_0
          getter: <testLibrary>::@class::C::@getter::f1
        hasInitializer isConst isOriginDeclaration isStatic f2
          reference: <testLibrary>::@class::C::@field::f2
          firstFragment: #F4
          type: int
          constantInitializer2: expression_1
          constantInitializer: expression_2
          getter: <testLibrary>::@class::C::@getter::f2
        hasInitializer isConst isOriginDeclaration isStatic f3
          reference: <testLibrary>::@class::C::@field::f3
          firstFragment: #F6
          type: int
          constantInitializer2: expression_3
          constantInitializer: expression_4
          getter: <testLibrary>::@class::C::@getter::f3
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F8
      getters
        isOriginVariable isStatic f1
          reference: <testLibrary>::@class::C::@getter::f1
          firstFragment: #F3
          returnType: int
          variable: <testLibrary>::@class::C::@field::f1
        isOriginVariable isStatic f2
          reference: <testLibrary>::@class::C::@getter::f2
          firstFragment: #F5
          returnType: int
          variable: <testLibrary>::@class::C::@field::f2
        isOriginVariable isStatic f3
          reference: <testLibrary>::@class::C::@getter::f3
          firstFragment: #F7
          returnType: int
          variable: <testLibrary>::@class::C::@field::f3
''');
  }

  test_const_constructor_inferred_args() async {
    var library = await buildLibrary(r'''
class C<T> {
  final T t;
  const C(this.t);
  const C.named(this.t);
}

const Object x = const C(0);
const Object y = const C.named(0);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          typeParameters
            #F2 T (nameOffset:8) (firstTokenOffset:8) (offset:8)
              element: #E0 T
          fields
            #F3 isFinal isOriginDeclaration t (nameOffset:23) (firstTokenOffset:23) (offset:23)
              element: <testLibrary>::@class::C::@field::t
              inducedGetter: #F4
          constructors
            #F5 isComplete isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:28) (offset:34)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
              typeNameOffset: 34
              formalParameters
                #F6 requiredPositional hasImplicitType isFinal isOriginDeclaration this.t (nameOffset:41) (firstTokenOffset:36) (offset:41)
                  element: <testLibrary>::@class::C::@constructor::new::@formalParameter::t
            #F7 isComplete isConst isOriginDeclaration named (nameOffset:55) (firstTokenOffset:47) (offset:55)
              element: <testLibrary>::@class::C::@constructor::named
              typeName: C
              typeNameOffset: 53
              periodOffset: 54
              formalParameters
                #F8 requiredPositional hasImplicitType isFinal isOriginDeclaration this.t (nameOffset:66) (firstTokenOffset:61) (offset:66)
                  element: <testLibrary>::@class::C::@constructor::named::@formalParameter::t
          getters
            #F4 isComplete isOriginVariable t (nameOffset:<null>) (firstTokenOffset:<null>) (offset:23)
              element: <testLibrary>::@class::C::@getter::t
              inducingVariable: #F3
      topLevelVariables
        #F9 hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:86) (firstTokenOffset:86) (offset:86)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @90
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: C @96
                  element: <testLibrary>::@class::C
                  type: C<int>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::C::@constructor::new
                  substitution: {T: int}
              argumentList: ArgumentList
                leftParenthesis: ( @97
                arguments2
                  IntegerLiteral
                    literal: 0 @98
                    staticType: int
                rightParenthesis: ) @99
              staticType: C<int>
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @90
              constructorName: ConstructorName
                type: NamedType
                  name: C @96
                  element: <testLibrary>::@class::C
                  type: C<int>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::C::@constructor::new
                  substitution: {T: int}
              argumentList: ArgumentList
                leftParenthesis: ( @97
                arguments
                  IntegerLiteral
                    literal: 0 @98
                    staticType: int
                rightParenthesis: ) @99
              staticType: C<int>
          inducedGetter: #F10
        #F11 hasInitializer isConst isOriginDeclaration isStatic y (nameOffset:115) (firstTokenOffset:115) (offset:115)
          element: <testLibrary>::@topLevelVariable::y
          constantInitializer2: expression_2
            TypeQualifiedConstructorInvocation
              keyword: const @119
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: C @125
                  element: <testLibrary>::@class::C
                  type: C<int>
                selector: ConstructorSelector
                  period: . @126
                  name2: named @127
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::C::@constructor::named
                  substitution: {T: int}
              argumentList: ArgumentList
                leftParenthesis: ( @132
                arguments2
                  IntegerLiteral
                    literal: 0 @133
                    staticType: int
                rightParenthesis: ) @134
              staticType: C<int>
          constantInitializer: expression_3
            InstanceCreationExpression
              keyword: const @119
              constructorName: ConstructorName
                type: NamedType
                  name: C @125
                  element: <testLibrary>::@class::C
                  type: C<int>
                period: . @126
                name: SimpleIdentifier
                  token: named @127
                  element: SubstitutedConstructorElementImpl
                    baseElement: <testLibrary>::@class::C::@constructor::named
                    substitution: {T: int}
                  staticType: null
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::C::@constructor::named
                  substitution: {T: int}
              argumentList: ArgumentList
                leftParenthesis: ( @132
                arguments
                  IntegerLiteral
                    literal: 0 @133
                    staticType: int
                rightParenthesis: ) @134
              staticType: C<int>
          inducedGetter: #F12
      getters
        #F10 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:86)
          element: <testLibrary>::@getter::x
          inducingVariable: #F9
        #F12 isComplete isOriginVariable isStatic y (nameOffset:<null>) (firstTokenOffset:<null>) (offset:115)
          element: <testLibrary>::@getter::y
          inducingVariable: #F11
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      fields
        hasEnclosingTypeParameterReference isFinal isOriginDeclaration t
          reference: <testLibrary>::@class::C::@field::t
          firstFragment: #F3
          type: T
          getter: <testLibrary>::@class::C::@getter::t
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F5
          formalParameters
            #E1 requiredPositional hasImplicitType isFinal this.t
              firstFragment: #F6
              type: T
              field: <testLibrary>::@class::C::@field::t
        hasEnclosingTypeParameterReference isConst isOriginDeclaration named
          reference: <testLibrary>::@class::C::@constructor::named
          firstFragment: #F7
          formalParameters
            #E2 requiredPositional hasImplicitType isFinal this.t
              firstFragment: #F8
              type: T
              field: <testLibrary>::@class::C::@field::t
      getters
        hasEnclosingTypeParameterReference isOriginVariable t
          reference: <testLibrary>::@class::C::@getter::t
          firstFragment: #F4
          returnType: T
          variable: <testLibrary>::@class::C::@field::t
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F9
      type: Object
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::x
    hasInitializer isConst isOriginDeclaration isStatic y
      reference: <testLibrary>::@topLevelVariable::y
      firstFragment: #F11
      type: Object
      constantInitializer2: expression_2
      constantInitializer: expression_3
      getter: <testLibrary>::@getter::y
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F10
      returnType: Object
      variable: <testLibrary>::@topLevelVariable::x
    isOriginVariable isStatic y
      reference: <testLibrary>::@getter::y
      firstFragment: #F12
      returnType: Object
      variable: <testLibrary>::@topLevelVariable::y
''');
    var x = library.firstFragment.topLevelVariables[0];
    var xExpr = x.constantInitializer2 as TypeQualifiedConstructorInvocation;
    var xType = xExpr.constructorReference.element!.returnType2;
    _assertTypeStr(xType, 'C<int>');
    var y = library.firstFragment.topLevelVariables[0];
    var yExpr = y.constantInitializer2 as TypeQualifiedConstructorInvocation;
    var yType = yExpr.constructorReference.element!.returnType2;
    _assertTypeStr(yType, 'C<int>');
  }

  test_const_constructorTearOff() async {
    var library = await buildLibrary(r'''
class A {
  A.named();
}

const v = A.named;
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
            #F2 isOriginDeclaration named (nameOffset:14) (firstTokenOffset:12) (offset:14)
              element: <testLibrary>::@class::A::@constructor::named
              typeName: A
              typeNameOffset: 12
              periodOffset: 13
      topLevelVariables
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:32) (firstTokenOffset:32) (offset:32)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            ConstructorTearOff
              qualifier: ConstructorQualifier
                name: A @36
                element: <testLibrary>::@class::A
                type: A
              selector: ConstructorSelector
                period: . @37
                name2: named @38
              element: <testLibrary>::@class::A::@constructor::named
              staticType: A Function()
          constantInitializer: expression_1
            ConstructorReference
              constructorName: ConstructorName
                type: NamedType
                  name: A @36
                  element: <testLibrary>::@class::A
                  type: null
                period: . @37
                name: SimpleIdentifier
                  token: named @38
                  element: <testLibrary>::@class::A::@constructor::named
                  staticType: null
                element: <testLibrary>::@class::A::@constructor::named
              staticType: A Function()
          inducedGetter: #F4
      getters
        #F4 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:32)
          element: <testLibrary>::@getter::v
          inducingVariable: #F3
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isOriginDeclaration named
          reference: <testLibrary>::@class::A::@constructor::named
          firstFragment: #F2
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F3
      type: A Function()
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F4
      returnType: A Function()
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_constructorTearOff_extension_generic_uninstantiated() async {
    var library = await buildLibrary(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}

const x = E.named;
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
            #F2 U (nameOffset:8) (firstTokenOffset:8) (offset:8)
              element: #E0 U
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
      extensions
        #F4 extension E (nameOffset:25) (firstTokenOffset:15) (offset:25)
          element: <testLibrary>::@extension::E
          typeParameters
            #F5 T (nameOffset:27) (firstTokenOffset:27) (offset:27)
              element: #E1 T
          constructors
            #F6 isComplete isFactory isOriginDeclaration named (nameOffset:56) (firstTokenOffset:48) (offset:56)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 48
              typeName: null
              formalParameters
                #F7 requiredPositional isOriginDeclaration t (nameOffset:64) (firstTokenOffset:62) (offset:64)
                  element: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
      topLevelVariables
        #F8 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:88) (firstTokenOffset:88) (offset:88)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            ConstructorTearOff
              qualifier: ConstructorQualifier
                name: E @92
                element: <testLibrary>::@extension::E
                type: A<List<dynamic>>
              selector: ConstructorSelector
                period: . @93
                name2: named @94
              element: <testLibrary>::@extension::E::@constructor::named
              staticType: A<List<T>> Function<T>(T)
          constantInitializer: expression_1
            ConstructorReference
              constructorName: ConstructorName
                type: NamedType
                  name: E @92
                  element: <testLibrary>::@extension::E
                  type: null
                period: . @93
                name: SimpleIdentifier
                  token: named @94
                  element: <testLibrary>::@extension::E::@constructor::named
                  staticType: null
                element: <testLibrary>::@extension::E::@constructor::named
              staticType: A<List<T>> Function<T>(T)
          inducedGetter: #F9
      getters
        #F9 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:88)
          element: <testLibrary>::@getter::x
          inducingVariable: #F8
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 U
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
        #E1 T
          firstFragment: #F5
      extendedType: A<List<T>>
      onDeclaration: <testLibrary>::@class::A
      constructors
        hasEnclosingTypeParameterReference isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F6
          formalParameters
            #E2 requiredPositional t
              firstFragment: #F7
              type: T
          returnType: A<List<T>>
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F8
      type: A<List<T>> Function<T>(T)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F9
      returnType: A<List<T>> Function<T>(T)
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_constructorTearOff_extension_generic_withTypeArguments() async {
    var library = await buildLibrary(r'''
class A<U> {}

extension E<T> on A<List<T>> {
  factory named(T t) => throw 0;
}

const x = E<int>.named;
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
            #F2 U (nameOffset:8) (firstTokenOffset:8) (offset:8)
              element: #E0 U
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
      extensions
        #F4 extension E (nameOffset:25) (firstTokenOffset:15) (offset:25)
          element: <testLibrary>::@extension::E
          typeParameters
            #F5 T (nameOffset:27) (firstTokenOffset:27) (offset:27)
              element: #E1 T
          constructors
            #F6 isComplete isFactory isOriginDeclaration named (nameOffset:56) (firstTokenOffset:48) (offset:56)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 48
              typeName: null
              formalParameters
                #F7 requiredPositional isOriginDeclaration t (nameOffset:64) (firstTokenOffset:62) (offset:64)
                  element: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
      topLevelVariables
        #F8 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:88) (firstTokenOffset:88) (offset:88)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            ConstructorTearOff
              qualifier: ConstructorQualifier
                name: E @92
                typeArguments: TypeArgumentList
                  leftBracket: < @93
                  arguments
                    NamedType
                      name: int @94
                      element: dart:core::@class::int
                      type: int
                  rightBracket: > @97
                element: <testLibrary>::@extension::E
                type: A<List<int>>
              selector: ConstructorSelector
                period: . @98
                name2: named @99
              element: SubstitutedConstructorElementImpl
                baseElement: <testLibrary>::@extension::E::@constructor::named
                substitution: {T: int}
              staticType: A<List<int>> Function(int)
          constantInitializer: expression_1
            ConstructorReference
              constructorName: ConstructorName
                type: NamedType
                  name: E @92
                  typeArguments: TypeArgumentList
                    leftBracket: < @93
                    arguments
                      NamedType
                        name: int @94
                        element: dart:core::@class::int
                        type: int
                    rightBracket: > @97
                  element: <testLibrary>::@extension::E
                  type: null
                period: . @98
                name: SimpleIdentifier
                  token: named @99
                  element: SubstitutedConstructorElementImpl
                    baseElement: <testLibrary>::@extension::E::@constructor::named
                    substitution: {T: int}
                  staticType: null
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@extension::E::@constructor::named
                  substitution: {T: int}
              staticType: A<List<int>> Function(int)
          inducedGetter: #F9
      getters
        #F9 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:88)
          element: <testLibrary>::@getter::x
          inducingVariable: #F8
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 U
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
        #E1 T
          firstFragment: #F5
      extendedType: A<List<T>>
      onDeclaration: <testLibrary>::@class::A
      constructors
        hasEnclosingTypeParameterReference isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F6
          formalParameters
            #E2 requiredPositional t
              firstFragment: #F7
              type: T
          returnType: A<List<T>>
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F8
      type: A<List<int>> Function(int)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F9
      returnType: A<List<int>> Function(int)
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_constructorTearOff_extension_notGeneric() async {
    var library = await buildLibrary(r'''
class A {}

extension E on A {
  factory named(int a) => throw 0;
}

const x = E.named;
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
          constructors
            #F4 isComplete isFactory isOriginDeclaration named (nameOffset:41) (firstTokenOffset:33) (offset:41)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 33
              typeName: null
              formalParameters
                #F5 requiredPositional isOriginDeclaration a (nameOffset:51) (firstTokenOffset:47) (offset:51)
                  element: <testLibrary>::@extension::E::@constructor::named::@formalParameter::a
      topLevelVariables
        #F6 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:75) (firstTokenOffset:75) (offset:75)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            ConstructorTearOff
              qualifier: ConstructorQualifier
                name: E @79
                element: <testLibrary>::@extension::E
                type: A
              selector: ConstructorSelector
                period: . @80
                name2: named @81
              element: <testLibrary>::@extension::E::@constructor::named
              staticType: A Function(int)
          constantInitializer: expression_1
            ConstructorReference
              constructorName: ConstructorName
                type: NamedType
                  name: E @79
                  element: <testLibrary>::@extension::E
                  type: null
                period: . @80
                name: SimpleIdentifier
                  token: named @81
                  element: <testLibrary>::@extension::E::@constructor::named
                  staticType: null
                element: <testLibrary>::@extension::E::@constructor::named
              staticType: A Function(int)
          inducedGetter: #F7
      getters
        #F7 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:75)
          element: <testLibrary>::@getter::x
          inducingVariable: #F6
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
      constructors
        isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F4
          formalParameters
            #E0 requiredPositional a
              firstFragment: #F5
              type: int
          returnType: A
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F6
      type: A Function(int)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F7
      returnType: A Function(int)
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_constructorTearOff_generic_typeAlias_inOwnAnnotation() async {
    var library = await buildLibrary(r'''
class A<T> {
  const A();
}

class B<T> {
  const B([Object? x]);
}

typedef X<@B(X.new) V, @B<V>() W> = A<V>;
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
            #F3 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:15) (offset:21)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 21
        #F4 class B (nameOffset:35) (firstTokenOffset:29) (offset:35)
          element: <testLibrary>::@class::B
          typeParameters
            #F5 T (nameOffset:37) (firstTokenOffset:37) (offset:37)
              element: #E1 T
          constructors
            #F6 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:44) (offset:50)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
              typeNameOffset: 50
              formalParameters
                #F7 optionalPositional isOriginDeclaration x (nameOffset:61) (firstTokenOffset:53) (offset:61)
                  element: <testLibrary>::@class::B::@constructor::new::@formalParameter::x
      typeAliases
        #F8 X (nameOffset:77) (firstTokenOffset:69) (offset:77)
          element: <testLibrary>::@typeAlias::X
          typeParameters
            #F9 V (nameOffset:89) (firstTokenOffset:79) (offset:89)
              element: #E2 V
              metadata
                annotation_0: Annotation
                  atSign: @ @79
                  expression: TypeQualifiedConstructorInvocation
                    constructorReference: ConstructorReference2
                      qualifier: ConstructorQualifier
                        name: B @80
                        element: <testLibrary>::@class::B
                        type: B<dynamic>
                      element: SubstitutedConstructorElementImpl
                        baseElement: <testLibrary>::@class::B::@constructor::new
                        substitution: {T: dynamic}
                    argumentList: ArgumentList
                      leftParenthesis: ( @81
                      arguments2
                        ConstructorTearOff
                          qualifier: ConstructorQualifier
                            name: X @82
                            element: <testLibrary>::@typeAlias::X
                            type: A<dynamic>
                              alias: <testLibrary>::@typeAlias::X
                                typeArguments
                                  dynamic
                                  dynamic
                          selector: ConstructorSelector
                            period: . @83
                            name2: new @84
                          element: SubstitutedConstructorElementImpl
                            baseElement: <testLibrary>::@class::A::@constructor::new
                            substitution: {T: V}
                          staticType: A<V> Function<V, W>()
                      arguments(v1)
                        ConstructorReference
                          constructorName: ConstructorName
                            type: NamedType
                              name: X @82
                              element: <testLibrary>::@typeAlias::X
                              type: null
                            period: . @83
                            name: SimpleIdentifier
                              token: new @84
                              element: SubstitutedConstructorElementImpl
                                baseElement: <testLibrary>::@class::A::@constructor::new
                                substitution: {T: V}
                              staticType: null
                            element: SubstitutedConstructorElementImpl
                              baseElement: <testLibrary>::@class::A::@constructor::new
                              substitution: {T: V}
                          staticType: A<V> Function<V, W>()
                      rightParenthesis: ) @87
                    staticType: B<dynamic>
                  name: SimpleIdentifier
                    token: B @80
                    element: <testLibrary>::@class::B
                    staticType: null
                  arguments: ArgumentList
                    leftParenthesis: ( @81
                    arguments
                      ConstructorReference
                        constructorName: ConstructorName
                          type: NamedType
                            name: X @82
                            element: <testLibrary>::@typeAlias::X
                            type: null
                          period: . @83
                          name: SimpleIdentifier
                            token: new @84
                            element: SubstitutedConstructorElementImpl
                              baseElement: <testLibrary>::@class::A::@constructor::new
                              substitution: {T: V}
                            staticType: null
                          element: SubstitutedConstructorElementImpl
                            baseElement: <testLibrary>::@class::A::@constructor::new
                            substitution: {T: V}
                        staticType: A<V> Function<V, W>()
                    rightParenthesis: ) @87
                  element: SubstitutedConstructorElementImpl
                    baseElement: <testLibrary>::@class::B::@constructor::new
                    substitution: {T: dynamic}
            #F10 W (nameOffset:100) (firstTokenOffset:92) (offset:100)
              element: #E3 W
              metadata
                annotation_1: Annotation
                  atSign: @ @92
                  expression: TypeQualifiedConstructorInvocation
                    constructorReference: ConstructorReference2
                      qualifier: ConstructorQualifier
                        name: B @93
                        typeArguments: TypeArgumentList
                          leftBracket: < @94
                          arguments
                            NamedType
                              name: V @95
                              element: #E2 V
                              type: V
                          rightBracket: > @96
                        element: <testLibrary>::@class::B
                        type: B<V>
                      element: SubstitutedConstructorElementImpl
                        baseElement: <testLibrary>::@class::B::@constructor::new
                        substitution: {T: V}
                    argumentList: ArgumentList
                      leftParenthesis: ( @97
                      rightParenthesis: ) @98
                    staticType: B<V>
                  name: SimpleIdentifier
                    token: B @93
                    element: <testLibrary>::@class::B
                    staticType: null
                  typeArguments: TypeArgumentList
                    leftBracket: < @94
                    arguments
                      NamedType
                        name: V @95
                        element: #E2 V
                        type: V
                    rightBracket: > @96
                  arguments: ArgumentList
                    leftParenthesis: ( @97
                    rightParenthesis: ) @98
                  element: SubstitutedConstructorElementImpl
                    baseElement: <testLibrary>::@class::B::@constructor::new
                    substitution: {T: V}
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
    isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F4
      typeParameters
        #E1 T
          firstFragment: #F5
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F6
          formalParameters
            #E4 optionalPositional x
              firstFragment: #F7
              type: Object?
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F8
      typeParameters
        #E2 V
          firstFragment: #F9
          variance: covariant
          metadata
            annotation_0
        #E3 W
          firstFragment: #F10
          variance: unrelated
          metadata
            annotation_1
      aliasedType: A<V>
''');
  }

  test_const_constructorTearOff_generic_typeAlias_typeParameters() async {
    var library = await buildLibrary(r'''
class A<T> {
  const A();
}

typedef X<V> = A<List<V>>;
typedef Y<W> = A<List<W>>;

const x = [X.new, Y.new];
''');

    var initializer = library.topLevelVariables.single.constantInitializer2;
    var elements = (initializer as ListLiteral).elements2;
    for (var (index, typeAlias) in library.typeAliases.indexed) {
      var tearOff = elements[index] as ConstructorTearOff;
      var returnType = tearOff.element!.returnType2 as InterfaceType;
      var listType = returnType.typeArguments.single as InterfaceType;
      expect(
        listType.typeArguments.single.element,
        same(typeAlias.typeParameters.single),
      );
    }
  }

  test_const_constructorTearOff_genericElementIsSubstituted() async {
    var library = await buildLibrary(r'''
class A<T> {
  const A();
}
typedef TA<T> = A<T>;

const inferred = TA.new;
const explicit = TA<int>.new;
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
            #F3 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:15) (offset:21)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 21
      typeAliases
        #F4 TA (nameOffset:36) (firstTokenOffset:28) (offset:36)
          element: <testLibrary>::@typeAlias::TA
          typeParameters
            #F5 T (nameOffset:39) (firstTokenOffset:39) (offset:39)
              element: #E1 T
      topLevelVariables
        #F6 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic inferred (nameOffset:57) (firstTokenOffset:57) (offset:57)
          element: <testLibrary>::@topLevelVariable::inferred
          constantInitializer2: expression_0
            ConstructorTearOff
              qualifier: ConstructorQualifier
                name: TA @68
                element: <testLibrary>::@typeAlias::TA
                type: A<dynamic>
                  alias: <testLibrary>::@typeAlias::TA
                    typeArguments
                      dynamic
              selector: ConstructorSelector
                period: . @70
                name2: new @71
              element: SubstitutedConstructorElementImpl
                baseElement: <testLibrary>::@class::A::@constructor::new
                substitution: {T: T}
              staticType: A<T> Function<T>()
          constantInitializer: expression_1
            ConstructorReference
              constructorName: ConstructorName
                type: NamedType
                  name: TA @68
                  element: <testLibrary>::@typeAlias::TA
                  type: null
                period: . @70
                name: SimpleIdentifier
                  token: new @71
                  element: SubstitutedConstructorElementImpl
                    baseElement: <testLibrary>::@class::A::@constructor::new
                    substitution: {T: T}
                  staticType: null
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::A::@constructor::new
                  substitution: {T: T}
              staticType: A<T> Function<T>()
          inducedGetter: #F7
        #F8 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic explicit (nameOffset:82) (firstTokenOffset:82) (offset:82)
          element: <testLibrary>::@topLevelVariable::explicit
          constantInitializer2: expression_2
            ConstructorTearOff
              qualifier: ConstructorQualifier
                name: TA @93
                typeArguments: TypeArgumentList
                  leftBracket: < @95
                  arguments
                    NamedType
                      name: int @96
                      element: dart:core::@class::int
                      type: int
                  rightBracket: > @99
                element: <testLibrary>::@typeAlias::TA
                type: A<int>
                  alias: <testLibrary>::@typeAlias::TA
                    typeArguments
                      int
              selector: ConstructorSelector
                period: . @100
                name2: new @101
              element: SubstitutedConstructorElementImpl
                baseElement: <testLibrary>::@class::A::@constructor::new
                substitution: {T: int}
              staticType: A<int> Function()
          constantInitializer: expression_3
            ConstructorReference
              constructorName: ConstructorName
                type: NamedType
                  name: TA @93
                  typeArguments: TypeArgumentList
                    leftBracket: < @95
                    arguments
                      NamedType
                        name: int @96
                        element: dart:core::@class::int
                        type: int
                    rightBracket: > @99
                  element: <testLibrary>::@typeAlias::TA
                  type: null
                period: . @100
                name: SimpleIdentifier
                  token: new @101
                  element: SubstitutedConstructorElementImpl
                    baseElement: <testLibrary>::@class::A::@constructor::new
                    substitution: {T: int}
                  staticType: null
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::A::@constructor::new
                  substitution: {T: int}
              staticType: A<int> Function()
          inducedGetter: #F9
      getters
        #F7 isComplete isOriginVariable isStatic inferred (nameOffset:<null>) (firstTokenOffset:<null>) (offset:57)
          element: <testLibrary>::@getter::inferred
          inducingVariable: #F6
        #F9 isComplete isOriginVariable isStatic explicit (nameOffset:<null>) (firstTokenOffset:<null>) (offset:82)
          element: <testLibrary>::@getter::explicit
          inducingVariable: #F8
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
  typeAliases
    isSimplyBounded TA
      reference: <testLibrary>::@typeAlias::TA
      firstFragment: #F4
      typeParameters
        #E1 T
          firstFragment: #F5
          variance: covariant
      aliasedType: A<T>
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer inferred
      reference: <testLibrary>::@topLevelVariable::inferred
      firstFragment: #F6
      type: A<T> Function<T>()
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::inferred
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer explicit
      reference: <testLibrary>::@topLevelVariable::explicit
      firstFragment: #F8
      type: A<int> Function()
      constantInitializer2: expression_2
      constantInitializer: expression_3
      getter: <testLibrary>::@getter::explicit
  getters
    isOriginVariable isStatic inferred
      reference: <testLibrary>::@getter::inferred
      firstFragment: #F7
      returnType: A<T> Function<T>()
      variable: <testLibrary>::@topLevelVariable::inferred
    isOriginVariable isStatic explicit
      reference: <testLibrary>::@getter::explicit
      firstFragment: #F9
      returnType: A<int> Function()
      variable: <testLibrary>::@topLevelVariable::explicit
''');
  }

  test_const_constructorTearOff_onDeclaration_generic_genericTypeAlias() async {
    var library = await buildLibrary(r'''
class A<T, U> {}

extension E<V1, V2> on A<V1, V2> {
  factory named() => throw 0;
}

typedef X<T> = A<T, int>;

const x = X.named;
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
            #F3 U (nameOffset:11) (firstTokenOffset:11) (offset:11)
              element: #E1 U
          constructors
            #F4 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
      extensions
        #F5 extension E (nameOffset:28) (firstTokenOffset:18) (offset:28)
          element: <testLibrary>::@extension::E
          typeParameters
            #F6 V1 (nameOffset:30) (firstTokenOffset:30) (offset:30)
              element: #E2 V1
            #F7 V2 (nameOffset:34) (firstTokenOffset:34) (offset:34)
              element: #E3 V2
          constructors
            #F8 isComplete isFactory isOriginDeclaration named (nameOffset:63) (firstTokenOffset:55) (offset:63)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 55
              typeName: null
      typeAliases
        #F9 X (nameOffset:94) (firstTokenOffset:86) (offset:94)
          element: <testLibrary>::@typeAlias::X
          typeParameters
            #F10 T (nameOffset:96) (firstTokenOffset:96) (offset:96)
              element: #E4 T
      topLevelVariables
        #F11 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:119) (firstTokenOffset:119) (offset:119)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            ConstructorTearOff
              qualifier: ConstructorQualifier
                name: X @123
                element: <testLibrary>::@typeAlias::X
                type: A<dynamic, int>
                  alias: <testLibrary>::@typeAlias::X
                    typeArguments
                      dynamic
              selector: ConstructorSelector
                period: . @124
                name2: named @125
              element: SubstitutedConstructorElementImpl
                baseElement: <testLibrary>::@extension::E::@constructor::named
                substitution: {V1: InvalidType, V2: InvalidType}
              staticType: InvalidType
          constantInitializer: expression_1
            ConstructorReference
              constructorName: ConstructorName
                type: NamedType
                  name: X @123
                  element: <testLibrary>::@typeAlias::X
                  type: null
                period: . @124
                name: SimpleIdentifier
                  token: named @125
                  element: SubstitutedConstructorElementImpl
                    baseElement: <testLibrary>::@extension::E::@constructor::named
                    substitution: {V1: InvalidType, V2: InvalidType}
                  staticType: null
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@extension::E::@constructor::named
                  substitution: {V1: InvalidType, V2: InvalidType}
              staticType: InvalidType
          inducedGetter: #F12
      getters
        #F12 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:119)
          element: <testLibrary>::@getter::x
          inducingVariable: #F11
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
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F5
      typeParameters
        #E2 V1
          firstFragment: #F6
        #E3 V2
          firstFragment: #F7
      extendedType: A<V1, V2>
      onDeclaration: <testLibrary>::@class::A
      constructors
        hasEnclosingTypeParameterReference isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F8
          returnType: A<V1, V2>
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F9
      typeParameters
        #E4 T
          firstFragment: #F10
          variance: covariant
      aliasedType: A<T, int>
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F11
      type: InvalidType
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F12
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_constructorTearOff_onDeclaration_generic_inferTypeFromContext() async {
    var library = await buildLibrary(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
}

const A<int, int> Function(int) x = A.named;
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
            #F3 U (nameOffset:11) (firstTokenOffset:11) (offset:11)
              element: #E1 U
          constructors
            #F4 isOriginDeclaration _ (nameOffset:20) (firstTokenOffset:18) (offset:20)
              element: <testLibrary>::@class::A::@constructor::_
              typeName: A
              typeNameOffset: 18
              periodOffset: 19
      extensions
        #F5 extension E (nameOffset:38) (firstTokenOffset:28) (offset:38)
          element: <testLibrary>::@extension::E
          typeParameters
            #F6 V (nameOffset:40) (firstTokenOffset:40) (offset:40)
              element: #E2 V
          constructors
            #F7 isComplete isFactory isOriginDeclaration named (nameOffset:66) (firstTokenOffset:58) (offset:66)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 58
              typeName: null
              formalParameters
                #F8 requiredPositional isOriginDeclaration v (nameOffset:74) (firstTokenOffset:72) (offset:74)
                  element: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
      topLevelVariables
        #F9 hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:124) (firstTokenOffset:124) (offset:124)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            ImplicitFunctionInstantiation
              operand: ConstructorTearOff
                qualifier: ConstructorQualifier
                  name: A @128
                  element: <testLibrary>::@class::A
                  type: A<dynamic, dynamic>
                selector: ConstructorSelector
                  period: . @129
                  name2: named @130
                element: <testLibrary>::@extension::E::@constructor::named
                staticType: A<V, V> Function<V>(V)
              staticType: A<int, int> Function(int)
              typeArgumentTypes
                int
          constantInitializer: expression_1
            ConstructorReference
              constructorName: ConstructorName
                type: NamedType
                  name: A @128
                  element: <testLibrary>::@class::A
                  type: null
                period: . @129
                name: SimpleIdentifier
                  token: named @130
                  element: SubstitutedConstructorElementImpl
                    baseElement: <testLibrary>::@extension::E::@constructor::named
                    substitution: {V: int}
                  staticType: null
                  tearOffTypeArgumentTypes
                    int
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@extension::E::@constructor::named
                  substitution: {V: int}
              staticType: A<int, int> Function(int)
          inducedGetter: #F10
      getters
        #F10 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:124)
          element: <testLibrary>::@getter::x
          inducingVariable: #F9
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
        hasEnclosingTypeParameterReference isOriginDeclaration _
          reference: <testLibrary>::@class::A::@constructor::_
          firstFragment: #F4
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F5
      typeParameters
        #E2 V
          firstFragment: #F6
      extendedType: A<V, V>
      onDeclaration: <testLibrary>::@class::A
      constructors
        hasEnclosingTypeParameterReference isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F7
          formalParameters
            #E3 requiredPositional v
              firstFragment: #F8
              type: V
          returnType: A<V, V>
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F9
      type: A<int, int> Function(int)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F10
      returnType: A<int, int> Function(int)
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_constructorTearOff_onDeclaration_generic_uninstantiated() async {
    var library = await buildLibrary(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
}

const x = A.named;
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
            #F3 U (nameOffset:11) (firstTokenOffset:11) (offset:11)
              element: #E1 U
          constructors
            #F4 isOriginDeclaration _ (nameOffset:20) (firstTokenOffset:18) (offset:20)
              element: <testLibrary>::@class::A::@constructor::_
              typeName: A
              typeNameOffset: 18
              periodOffset: 19
      extensions
        #F5 extension E (nameOffset:38) (firstTokenOffset:28) (offset:38)
          element: <testLibrary>::@extension::E
          typeParameters
            #F6 V (nameOffset:40) (firstTokenOffset:40) (offset:40)
              element: #E2 V
          constructors
            #F7 isComplete isFactory isOriginDeclaration named (nameOffset:66) (firstTokenOffset:58) (offset:66)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 58
              typeName: null
              formalParameters
                #F8 requiredPositional isOriginDeclaration v (nameOffset:74) (firstTokenOffset:72) (offset:74)
                  element: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
      topLevelVariables
        #F9 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:98) (firstTokenOffset:98) (offset:98)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            ConstructorTearOff
              qualifier: ConstructorQualifier
                name: A @102
                element: <testLibrary>::@class::A
                type: A<dynamic, dynamic>
              selector: ConstructorSelector
                period: . @103
                name2: named @104
              element: <testLibrary>::@extension::E::@constructor::named
              staticType: A<V, V> Function<V>(V)
          constantInitializer: expression_1
            ConstructorReference
              constructorName: ConstructorName
                type: NamedType
                  name: A @102
                  element: <testLibrary>::@class::A
                  type: null
                period: . @103
                name: SimpleIdentifier
                  token: named @104
                  element: <testLibrary>::@extension::E::@constructor::named
                  staticType: null
                element: <testLibrary>::@extension::E::@constructor::named
              staticType: A<V, V> Function<V>(V)
          inducedGetter: #F10
      getters
        #F10 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:98)
          element: <testLibrary>::@getter::x
          inducingVariable: #F9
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
        hasEnclosingTypeParameterReference isOriginDeclaration _
          reference: <testLibrary>::@class::A::@constructor::_
          firstFragment: #F4
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F5
      typeParameters
        #E2 V
          firstFragment: #F6
      extendedType: A<V, V>
      onDeclaration: <testLibrary>::@class::A
      constructors
        hasEnclosingTypeParameterReference isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F7
          formalParameters
            #E3 requiredPositional v
              firstFragment: #F8
              type: V
          returnType: A<V, V>
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F9
      type: A<V, V> Function<V>(V)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F10
      returnType: A<V, V> Function<V>(V)
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_constructorTearOff_onDeclaration_generic_withTypeArguments() async {
    var library = await buildLibrary(r'''
class A<T, U> {
  A._();
}

extension E<V> on A<V, V> {
  factory named(V v) => throw 0;
}

const x = A<num, int>.named;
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
            #F3 U (nameOffset:11) (firstTokenOffset:11) (offset:11)
              element: #E1 U
          constructors
            #F4 isOriginDeclaration _ (nameOffset:20) (firstTokenOffset:18) (offset:20)
              element: <testLibrary>::@class::A::@constructor::_
              typeName: A
              typeNameOffset: 18
              periodOffset: 19
      extensions
        #F5 extension E (nameOffset:38) (firstTokenOffset:28) (offset:38)
          element: <testLibrary>::@extension::E
          typeParameters
            #F6 V (nameOffset:40) (firstTokenOffset:40) (offset:40)
              element: #E2 V
          constructors
            #F7 isComplete isFactory isOriginDeclaration named (nameOffset:66) (firstTokenOffset:58) (offset:66)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 58
              typeName: null
              formalParameters
                #F8 requiredPositional isOriginDeclaration v (nameOffset:74) (firstTokenOffset:72) (offset:74)
                  element: <testLibrary>::@extension::E::@constructor::named::@formalParameter::v
      topLevelVariables
        #F9 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:98) (firstTokenOffset:98) (offset:98)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            ConstructorTearOff
              qualifier: ConstructorQualifier
                name: A @102
                typeArguments: TypeArgumentList
                  leftBracket: < @103
                  arguments
                    NamedType
                      name: num @104
                      element: dart:core::@class::num
                      type: num
                    NamedType
                      name: int @109
                      element: dart:core::@class::int
                      type: int
                  rightBracket: > @112
                element: <testLibrary>::@class::A
                type: A<num, int>
              selector: ConstructorSelector
                period: . @113
                name2: named @114
              element: SubstitutedConstructorElementImpl
                baseElement: <testLibrary>::@extension::E::@constructor::named
                substitution: {V: int}
              staticType: A<num, int> Function(int)
          constantInitializer: expression_1
            ConstructorReference
              constructorName: ConstructorName
                type: NamedType
                  name: A @102
                  typeArguments: TypeArgumentList
                    leftBracket: < @103
                    arguments
                      NamedType
                        name: num @104
                        element: dart:core::@class::num
                        type: num
                      NamedType
                        name: int @109
                        element: dart:core::@class::int
                        type: int
                    rightBracket: > @112
                  element: <testLibrary>::@class::A
                  type: null
                period: . @113
                name: SimpleIdentifier
                  token: named @114
                  element: SubstitutedConstructorElementImpl
                    baseElement: <testLibrary>::@extension::E::@constructor::named
                    substitution: {V: int}
                  staticType: null
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@extension::E::@constructor::named
                  substitution: {V: int}
              staticType: A<num, int> Function(int)
          inducedGetter: #F10
      getters
        #F10 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:98)
          element: <testLibrary>::@getter::x
          inducingVariable: #F9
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
        hasEnclosingTypeParameterReference isOriginDeclaration _
          reference: <testLibrary>::@class::A::@constructor::_
          firstFragment: #F4
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F5
      typeParameters
        #E2 V
          firstFragment: #F6
      extendedType: A<V, V>
      onDeclaration: <testLibrary>::@class::A
      constructors
        hasEnclosingTypeParameterReference isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F7
          formalParameters
            #E3 requiredPositional v
              firstFragment: #F8
              type: V
          returnType: A<V, V>
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F9
      type: A<num, int> Function(int)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F10
      returnType: A<num, int> Function(int)
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_constructorTearOff_onDeclaration_notGeneric() async {
    var library = await buildLibrary(r'''
class A {}

extension E on A {
  factory named() => throw 0;
}

const x = A.named;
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
          constructors
            #F4 isComplete isFactory isOriginDeclaration named (nameOffset:41) (firstTokenOffset:33) (offset:41)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 33
              typeName: null
      topLevelVariables
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:70) (firstTokenOffset:70) (offset:70)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            ConstructorTearOff
              qualifier: ConstructorQualifier
                name: A @74
                element: <testLibrary>::@class::A
                type: A
              selector: ConstructorSelector
                period: . @75
                name2: named @76
              element: <testLibrary>::@extension::E::@constructor::named
              staticType: A Function()
          constantInitializer: expression_1
            ConstructorReference
              constructorName: ConstructorName
                type: NamedType
                  name: A @74
                  element: <testLibrary>::@class::A
                  type: null
                period: . @75
                name: SimpleIdentifier
                  token: named @76
                  element: <testLibrary>::@extension::E::@constructor::named
                  staticType: null
                element: <testLibrary>::@extension::E::@constructor::named
              staticType: A Function()
          inducedGetter: #F6
      getters
        #F6 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:70)
          element: <testLibrary>::@getter::x
          inducingVariable: #F5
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
      constructors
        isFactory isOriginDeclaration named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F4
          returnType: A
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F5
      type: A Function()
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F6
      returnType: A Function()
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_dotShorthand_constructor_explicit() async {
    var library = await buildLibrary(r'''
class A {
  const A();
}

const A a = const .new();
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
            #F2 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:18)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 18
      topLevelVariables
        #F3 hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:34) (firstTokenOffset:34) (offset:34)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            DotShorthandConstructorInvocation2
              constKeyword: const @38
              period: . @44
              name: new @45
              argumentList: ArgumentList
                leftParenthesis: ( @48
                rightParenthesis: ) @49
              shorthandContext: ValidDotShorthandContextResolution
                declaration: <testLibrary>::@class::A
              element: <testLibrary>::@class::A::@constructor::new
              staticType: A
          constantInitializer: expression_1
            DotShorthandConstructorInvocation
              constKeyword: const @38
              period: . @44
              constructorName: SimpleIdentifier
                token: new @45
                element: <testLibrary>::@class::A::@constructor::new
                staticType: null
              argumentList: ArgumentList
                leftParenthesis: ( @48
                rightParenthesis: ) @49
              staticType: A
          inducedGetter: #F4
      getters
        #F4 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
          element: <testLibrary>::@getter::a
          inducingVariable: #F3
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F3
      type: A
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F4
      returnType: A
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_dotShorthand_constructor_extension() async {
    var library = await buildLibrary(r'''
class A<T, U> {
  const A();
}

extension E<V> on A<V, V> {
  const factory named() = A<V, V>;
}

const A<int, int> a = .named();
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
            #F3 U (nameOffset:11) (firstTokenOffset:11) (offset:11)
              element: #E1 U
          constructors
            #F4 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:18) (offset:24)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 24
      extensions
        #F5 extension E (nameOffset:42) (firstTokenOffset:32) (offset:42)
          element: <testLibrary>::@extension::E
          typeParameters
            #F6 V (nameOffset:44) (firstTokenOffset:44) (offset:44)
              element: #E2 V
          constructors
            #F7 isComplete isConst isFactory isOriginDeclaration isRedirecting named (nameOffset:76) (firstTokenOffset:62) (offset:76)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 68
              typeName: null
      topLevelVariables
        #F8 hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:116) (firstTokenOffset:116) (offset:116)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            DotShorthandConstructorInvocation2
              period: . @120
              name: named @121
              argumentList: ArgumentList
                leftParenthesis: ( @126
                rightParenthesis: ) @127
              shorthandContext: ValidDotShorthandContextResolution
                declaration: <testLibrary>::@class::A
              element: SubstitutedConstructorElementImpl
                baseElement: <testLibrary>::@extension::E::@constructor::named
                substitution: {V: int}
              staticType: A<int, int>
          constantInitializer: expression_1
            DotShorthandConstructorInvocation
              period: . @120
              constructorName: SimpleIdentifier
                token: named @121
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@extension::E::@constructor::named
                  substitution: {V: int}
                staticType: null
              argumentList: ArgumentList
                leftParenthesis: ( @126
                rightParenthesis: ) @127
              staticType: A<int, int>
          inducedGetter: #F9
      getters
        #F9 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:116)
          element: <testLibrary>::@getter::a
          inducingVariable: #F8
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
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F4
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F5
      typeParameters
        #E2 V
          firstFragment: #F6
      extendedType: A<V, V>
      onDeclaration: <testLibrary>::@class::A
      constructors
        hasEnclosingTypeParameterReference isConst isFactory isOriginDeclaration isRedirecting named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F7
          returnType: A<V, V>
          redirectedConstructor: SubstitutedConstructorElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::new
            substitution: {T: V, U: V}
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F8
      type: A<int, int>
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F9
      returnType: A<int, int>
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_dotShorthand_constructor_implicit() async {
    var library = await buildLibrary(r'''
class A {
  const A();
}

const A a = .new();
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
            #F2 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:18)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 18
      topLevelVariables
        #F3 hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:34) (firstTokenOffset:34) (offset:34)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            DotShorthandConstructorInvocation2
              period: . @38
              name: new @39
              argumentList: ArgumentList
                leftParenthesis: ( @42
                rightParenthesis: ) @43
              shorthandContext: ValidDotShorthandContextResolution
                declaration: <testLibrary>::@class::A
              element: <testLibrary>::@class::A::@constructor::new
              staticType: A
          constantInitializer: expression_1
            DotShorthandConstructorInvocation
              period: . @38
              constructorName: SimpleIdentifier
                token: new @39
                element: <testLibrary>::@class::A::@constructor::new
                staticType: null
              argumentList: ArgumentList
                leftParenthesis: ( @42
                rightParenthesis: ) @43
              staticType: A
          inducedGetter: #F4
      getters
        #F4 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
          element: <testLibrary>::@getter::a
          inducingVariable: #F3
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F3
      type: A
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F4
      returnType: A
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_dotShorthand_constructor_implicit_unknownTypeInContext() async {
    var library = await buildLibrary(r'''
class A<T> {
  const A(B<T> b);
}

class B<T> {
  static const B<int> foo = B();
  const B();
  static B<int> bar() => B();
}

const a = A(.new());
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
            #F3 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:15) (offset:21)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 21
              formalParameters
                #F4 requiredPositional isOriginDeclaration b (nameOffset:28) (firstTokenOffset:23) (offset:28)
                  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::b
        #F5 class B (nameOffset:41) (firstTokenOffset:35) (offset:41)
          element: <testLibrary>::@class::B
          typeParameters
            #F6 T (nameOffset:43) (firstTokenOffset:43) (offset:43)
              element: #E1 T
          fields
            #F7 hasInitializer isConst isOriginDeclaration isStatic foo (nameOffset:70) (firstTokenOffset:70) (offset:70)
              element: <testLibrary>::@class::B::@field::foo
              constantInitializer2: expression_0
                TypeQualifiedConstructorInvocation
                  constructorReference: ConstructorReference2
                    qualifier: ConstructorQualifier
                      name: B @76
                      element: <testLibrary>::@class::B
                      type: B<int>
                    element: SubstitutedConstructorElementImpl
                      baseElement: <testLibrary>::@class::B::@constructor::new
                      substitution: {T: int}
                  argumentList: ArgumentList
                    leftParenthesis: ( @77
                    rightParenthesis: ) @78
                  staticType: B<int>
              constantInitializer: expression_1
                InstanceCreationExpression
                  constructorName: ConstructorName
                    type: NamedType
                      name: B @76
                      element: <testLibrary>::@class::B
                      type: B<int>
                    element: SubstitutedConstructorElementImpl
                      baseElement: <testLibrary>::@class::B::@constructor::new
                      substitution: {T: int}
                  argumentList: ArgumentList
                    leftParenthesis: ( @77
                    rightParenthesis: ) @78
                  staticType: B<int>
              inducedGetter: #F8
          constructors
            #F9 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:83) (offset:89)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
              typeNameOffset: 89
          getters
            #F8 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:70)
              element: <testLibrary>::@class::B::@getter::foo
              inducingVariable: #F7
          methods
            #F10 isComplete isOriginDeclaration isStatic bar (nameOffset:110) (firstTokenOffset:96) (offset:110)
              element: <testLibrary>::@class::B::@method::bar
      topLevelVariables
        #F11 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:133) (firstTokenOffset:133) (offset:133)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_2
            TypeQualifiedConstructorInvocation
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: A @137
                  element: <testLibrary>::@class::A
                  type: A<dynamic>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::A::@constructor::new
                  substitution: {T: dynamic}
              argumentList: ArgumentList
                leftParenthesis: ( @138
                arguments2
                  DotShorthandConstructorInvocation2
                    period: . @139
                    name: new @140
                    argumentList: ArgumentList
                      leftParenthesis: ( @143
                      rightParenthesis: ) @144
                    shorthandContext: ValidDotShorthandContextResolution
                      declaration: <testLibrary>::@class::B
                    element: SubstitutedConstructorElementImpl
                      baseElement: <testLibrary>::@class::B::@constructor::new
                      substitution: {T: dynamic}
                    staticType: B<dynamic>
                rightParenthesis: ) @145
              staticType: A<dynamic>
          constantInitializer: expression_3
            InstanceCreationExpression
              constructorName: ConstructorName
                type: NamedType
                  name: A @137
                  element: <testLibrary>::@class::A
                  type: A<dynamic>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::A::@constructor::new
                  substitution: {T: dynamic}
              argumentList: ArgumentList
                leftParenthesis: ( @138
                arguments
                  DotShorthandConstructorInvocation
                    period: . @139
                    constructorName: SimpleIdentifier
                      token: new @140
                      element: SubstitutedConstructorElementImpl
                        baseElement: <testLibrary>::@class::B::@constructor::new
                        substitution: {T: dynamic}
                      staticType: null
                    argumentList: ArgumentList
                      leftParenthesis: ( @143
                      rightParenthesis: ) @144
                    staticType: B<dynamic>
                rightParenthesis: ) @145
              staticType: A<dynamic>
          inducedGetter: #F12
      getters
        #F12 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:133)
          element: <testLibrary>::@getter::a
          inducingVariable: #F11
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
          formalParameters
            #E2 requiredPositional b
              firstFragment: #F4
              type: B<T>
    isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F5
      typeParameters
        #E1 T
          firstFragment: #F6
      fields
        hasInitializer isConst isOriginDeclaration isStatic foo
          reference: <testLibrary>::@class::B::@field::foo
          firstFragment: #F7
          type: B<int>
          constantInitializer2: expression_0
          constantInitializer: expression_1
          getter: <testLibrary>::@class::B::@getter::foo
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F9
      getters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@class::B::@getter::foo
          firstFragment: #F8
          returnType: B<int>
          variable: <testLibrary>::@class::B::@field::foo
      methods
        isOriginDeclaration isStatic bar
          reference: <testLibrary>::@class::B::@method::bar
          firstFragment: #F10
          returnType: B<int>
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F11
      type: A<dynamic>
      constantInitializer2: expression_2
      constantInitializer: expression_3
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F12
      returnType: A<dynamic>
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_dotShorthand_constructor_implicit_unknownTypeInContext_noDeclaration() async {
    var library = await buildLibrary(r'''
import 'dart:async';

class A<T> {
  const A(FutureOr<T> b);
}

const a = A(.new());
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        dart:async
      classes
        #F1 class A (nameOffset:28) (firstTokenOffset:22) (offset:28)
          element: <testLibrary>::@class::A
          typeParameters
            #F2 T (nameOffset:30) (firstTokenOffset:30) (offset:30)
              element: #E0 T
          constructors
            #F3 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:37) (offset:43)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 43
              formalParameters
                #F4 requiredPositional isOriginDeclaration b (nameOffset:57) (firstTokenOffset:45) (offset:57)
                  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::b
      topLevelVariables
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:70) (firstTokenOffset:70) (offset:70)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: A @74
                  element: <testLibrary>::@class::A
                  type: A<InvalidType>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::A::@constructor::new
                  substitution: {T: InvalidType}
              argumentList: ArgumentList
                leftParenthesis: ( @75
                arguments2
                  DotShorthandMethodInvocation
                    period: . @76
                    name: new @77
                    argumentList: ArgumentList
                      leftParenthesis: ( @80
                      rightParenthesis: ) @81
                    shorthandContext: InvalidDotShorthandContextResolution
                    resolution: InvalidInvocationResolution
                      recoveryElement: <null>
                      type: InvalidType
                    staticType: InvalidType
                rightParenthesis: ) @82
              staticType: A<InvalidType>
          constantInitializer: expression_1
            InstanceCreationExpression
              constructorName: ConstructorName
                type: NamedType
                  name: A @74
                  element: <testLibrary>::@class::A
                  type: A<InvalidType>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::A::@constructor::new
                  substitution: {T: InvalidType}
              argumentList: ArgumentList
                leftParenthesis: ( @75
                arguments
                  DotShorthandInvocation
                    period: . @76
                    memberName: SimpleIdentifier
                      token: new @77
                      element: <null>
                      staticType: InvalidType
                    argumentList: ArgumentList
                      leftParenthesis: ( @80
                      rightParenthesis: ) @81
                    staticInvokeType: InvalidType
                    staticType: InvalidType
                rightParenthesis: ) @82
              staticType: A<InvalidType>
          inducedGetter: #F6
      getters
        #F6 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:70)
          element: <testLibrary>::@getter::a
          inducingVariable: #F5
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
          formalParameters
            #E1 requiredPositional b
              firstFragment: #F4
              type: FutureOr<T>
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F5
      type: A<InvalidType>
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F6
      returnType: A<InvalidType>
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_dotShorthand_constructorTearOff_generic() async {
    var library = await buildLibrary(r'''
class A<T> {
  const A();
}

const A<int> x = .new;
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
            #F3 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:15) (offset:21)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 21
      topLevelVariables
        #F4 hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:42) (firstTokenOffset:42) (offset:42)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            DotShorthandNameExpression
              period: . @46
              name: new @47
              shorthandContext: ValidDotShorthandContextResolution
                declaration: <testLibrary>::@class::A
              resolution: ExecutableTearOffResolution
                element: <testLibrary>::@class::A::@constructor::new
                type: A<T> Function<T>()
              staticType: A<T> Function<T>()
          constantInitializer: expression_1
            DotShorthandPropertyAccess
              period: . @46
              propertyName: SimpleIdentifier
                token: new @47
                element: <testLibrary>::@class::A::@constructor::new
                staticType: A<T> Function<T>()
              staticType: A<T> Function<T>()
          inducedGetter: #F5
      getters
        #F5 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:42)
          element: <testLibrary>::@getter::x
          inducingVariable: #F4
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F4
      type: A<int>
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F5
      returnType: A<int>
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_dotShorthand_invalid_methodInvocation() async {
    var library = await buildLibrary(r'''
class A {
  static A method() => A();
}

const A a = .method();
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
          methods
            #F3 isComplete isOriginDeclaration isStatic method (nameOffset:21) (firstTokenOffset:12) (offset:21)
              element: <testLibrary>::@class::A::@method::method
      topLevelVariables
        #F4 hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:49) (firstTokenOffset:49) (offset:49)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            DotShorthandMethodInvocation
              period: . @53
              name: method @54
              argumentList: ArgumentList
                leftParenthesis: ( @60
                rightParenthesis: ) @61
              shorthandContext: ValidDotShorthandContextResolution
                declaration: <testLibrary>::@class::A
              resolution: ExecutableInvocationResolution
                element: <testLibrary>::@class::A::@method::method
                invokeType: A Function()
                type: A
              staticType: A
          constantInitializer: expression_1
            DotShorthandInvocation
              period: . @53
              memberName: SimpleIdentifier
                token: method @54
                element: <testLibrary>::@class::A::@method::method
                staticType: A Function()
              argumentList: ArgumentList
                leftParenthesis: ( @60
                rightParenthesis: ) @61
              staticInvokeType: A Function()
              staticType: A
          inducedGetter: #F5
      getters
        #F5 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:49)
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
      methods
        isOriginDeclaration isStatic method
          reference: <testLibrary>::@class::A::@method::method
          firstFragment: #F3
          returnType: A
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F4
      type: A
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F5
      returnType: A
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_dotShorthand_invalid_methodInvocation_unknownTypeInContext() async {
    var library = await buildLibrary(r'''
class A<T> {
  const A(B<T> b);
}

class B<T> {
  static const B<int> foo = B();
  const B();
  static B<int> bar() => B();
}

const a = A(.bar());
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
            #F3 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:15) (offset:21)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 21
              formalParameters
                #F4 requiredPositional isOriginDeclaration b (nameOffset:28) (firstTokenOffset:23) (offset:28)
                  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::b
        #F5 class B (nameOffset:41) (firstTokenOffset:35) (offset:41)
          element: <testLibrary>::@class::B
          typeParameters
            #F6 T (nameOffset:43) (firstTokenOffset:43) (offset:43)
              element: #E1 T
          fields
            #F7 hasInitializer isConst isOriginDeclaration isStatic foo (nameOffset:70) (firstTokenOffset:70) (offset:70)
              element: <testLibrary>::@class::B::@field::foo
              constantInitializer2: expression_0
                TypeQualifiedConstructorInvocation
                  constructorReference: ConstructorReference2
                    qualifier: ConstructorQualifier
                      name: B @76
                      element: <testLibrary>::@class::B
                      type: B<int>
                    element: SubstitutedConstructorElementImpl
                      baseElement: <testLibrary>::@class::B::@constructor::new
                      substitution: {T: int}
                  argumentList: ArgumentList
                    leftParenthesis: ( @77
                    rightParenthesis: ) @78
                  staticType: B<int>
              constantInitializer: expression_1
                InstanceCreationExpression
                  constructorName: ConstructorName
                    type: NamedType
                      name: B @76
                      element: <testLibrary>::@class::B
                      type: B<int>
                    element: SubstitutedConstructorElementImpl
                      baseElement: <testLibrary>::@class::B::@constructor::new
                      substitution: {T: int}
                  argumentList: ArgumentList
                    leftParenthesis: ( @77
                    rightParenthesis: ) @78
                  staticType: B<int>
              inducedGetter: #F8
          constructors
            #F9 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:83) (offset:89)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
              typeNameOffset: 89
          getters
            #F8 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:70)
              element: <testLibrary>::@class::B::@getter::foo
              inducingVariable: #F7
          methods
            #F10 isComplete isOriginDeclaration isStatic bar (nameOffset:110) (firstTokenOffset:96) (offset:110)
              element: <testLibrary>::@class::B::@method::bar
      topLevelVariables
        #F11 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:133) (firstTokenOffset:133) (offset:133)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_2
            TypeQualifiedConstructorInvocation
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: A @137
                  element: <testLibrary>::@class::A
                  type: A<int>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::A::@constructor::new
                  substitution: {T: int}
              argumentList: ArgumentList
                leftParenthesis: ( @138
                arguments2
                  DotShorthandMethodInvocation
                    period: . @139
                    name: bar @140
                    argumentList: ArgumentList
                      leftParenthesis: ( @143
                      rightParenthesis: ) @144
                    shorthandContext: ValidDotShorthandContextResolution
                      declaration: <testLibrary>::@class::B
                    resolution: ExecutableInvocationResolution
                      element: <testLibrary>::@class::B::@method::bar
                      invokeType: B<int> Function()
                      type: B<int>
                    staticType: B<int>
                rightParenthesis: ) @145
              staticType: A<int>
          constantInitializer: expression_3
            InstanceCreationExpression
              constructorName: ConstructorName
                type: NamedType
                  name: A @137
                  element: <testLibrary>::@class::A
                  type: A<int>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::A::@constructor::new
                  substitution: {T: int}
              argumentList: ArgumentList
                leftParenthesis: ( @138
                arguments
                  DotShorthandInvocation
                    period: . @139
                    memberName: SimpleIdentifier
                      token: bar @140
                      element: <testLibrary>::@class::B::@method::bar
                      staticType: B<int> Function()
                    argumentList: ArgumentList
                      leftParenthesis: ( @143
                      rightParenthesis: ) @144
                    staticInvokeType: B<int> Function()
                    staticType: B<int>
                rightParenthesis: ) @145
              staticType: A<int>
          inducedGetter: #F12
      getters
        #F12 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:133)
          element: <testLibrary>::@getter::a
          inducingVariable: #F11
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
          formalParameters
            #E2 requiredPositional b
              firstFragment: #F4
              type: B<T>
    isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F5
      typeParameters
        #E1 T
          firstFragment: #F6
      fields
        hasInitializer isConst isOriginDeclaration isStatic foo
          reference: <testLibrary>::@class::B::@field::foo
          firstFragment: #F7
          type: B<int>
          constantInitializer2: expression_0
          constantInitializer: expression_1
          getter: <testLibrary>::@class::B::@getter::foo
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F9
      getters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@class::B::@getter::foo
          firstFragment: #F8
          returnType: B<int>
          variable: <testLibrary>::@class::B::@field::foo
      methods
        isOriginDeclaration isStatic bar
          reference: <testLibrary>::@class::B::@method::bar
          firstFragment: #F10
          returnType: B<int>
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F11
      type: A<int>
      constantInitializer2: expression_2
      constantInitializer: expression_3
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F12
      returnType: A<int>
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_dotShorthand_invalid_methodInvocation_unknownTypeInContext_noDeclaration() async {
    var library = await buildLibrary(r'''
import 'dart:async';

class A<T> {
  const A(FutureOr<T> b);
}

const a = A(.bar());
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        dart:async
      classes
        #F1 class A (nameOffset:28) (firstTokenOffset:22) (offset:28)
          element: <testLibrary>::@class::A
          typeParameters
            #F2 T (nameOffset:30) (firstTokenOffset:30) (offset:30)
              element: #E0 T
          constructors
            #F3 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:37) (offset:43)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 43
              formalParameters
                #F4 requiredPositional isOriginDeclaration b (nameOffset:57) (firstTokenOffset:45) (offset:57)
                  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::b
      topLevelVariables
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:70) (firstTokenOffset:70) (offset:70)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: A @74
                  element: <testLibrary>::@class::A
                  type: A<InvalidType>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::A::@constructor::new
                  substitution: {T: InvalidType}
              argumentList: ArgumentList
                leftParenthesis: ( @75
                arguments2
                  DotShorthandMethodInvocation
                    period: . @76
                    name: bar @77
                    argumentList: ArgumentList
                      leftParenthesis: ( @80
                      rightParenthesis: ) @81
                    shorthandContext: InvalidDotShorthandContextResolution
                    resolution: InvalidInvocationResolution
                      recoveryElement: <null>
                      type: InvalidType
                    staticType: InvalidType
                rightParenthesis: ) @82
              staticType: A<InvalidType>
          constantInitializer: expression_1
            InstanceCreationExpression
              constructorName: ConstructorName
                type: NamedType
                  name: A @74
                  element: <testLibrary>::@class::A
                  type: A<InvalidType>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::A::@constructor::new
                  substitution: {T: InvalidType}
              argumentList: ArgumentList
                leftParenthesis: ( @75
                arguments
                  DotShorthandInvocation
                    period: . @76
                    memberName: SimpleIdentifier
                      token: bar @77
                      element: <null>
                      staticType: InvalidType
                    argumentList: ArgumentList
                      leftParenthesis: ( @80
                      rightParenthesis: ) @81
                    staticInvokeType: InvalidType
                    staticType: InvalidType
                rightParenthesis: ) @82
              staticType: A<InvalidType>
          inducedGetter: #F6
      getters
        #F6 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:70)
          element: <testLibrary>::@getter::a
          inducingVariable: #F5
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
          formalParameters
            #E1 requiredPositional b
              firstFragment: #F4
              type: FutureOr<T>
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F5
      type: A<InvalidType>
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F6
      returnType: A<InvalidType>
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_dotShorthand_property() async {
    var library = await buildLibrary(r'''
class A {
  static const A a = A();
  const A();
}

const A a = .a;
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
          fields
            #F2 hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:27) (firstTokenOffset:27) (offset:27)
              element: <testLibrary>::@class::A::@field::a
              constantInitializer2: expression_0
                TypeQualifiedConstructorInvocation
                  constructorReference: ConstructorReference2
                    qualifier: ConstructorQualifier
                      name: A @31
                      element: <testLibrary>::@class::A
                      type: A
                    element: <testLibrary>::@class::A::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @32
                    rightParenthesis: ) @33
                  staticType: A
              constantInitializer: expression_1
                InstanceCreationExpression
                  constructorName: ConstructorName
                    type: NamedType
                      name: A @31
                      element: <testLibrary>::@class::A
                      type: A
                    element: <testLibrary>::@class::A::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @32
                    rightParenthesis: ) @33
                  staticType: A
              inducedGetter: #F3
          constructors
            #F4 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:38) (offset:44)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 44
          getters
            #F3 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:27)
              element: <testLibrary>::@class::A::@getter::a
              inducingVariable: #F2
      topLevelVariables
        #F5 hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:60) (firstTokenOffset:60) (offset:60)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_2
            DotShorthandNameExpression
              period: . @64
              name: a @65
              shorthandContext: ValidDotShorthandContextResolution
                declaration: <testLibrary>::@class::A
              resolution: GetterInvocationResolution
                element: <testLibrary>::@class::A::@getter::a
                type: A
              staticType: A
          constantInitializer: expression_3
            DotShorthandPropertyAccess
              period: . @64
              propertyName: SimpleIdentifier
                token: a @65
                element: <testLibrary>::@class::A::@getter::a
                staticType: A
              staticType: A
          inducedGetter: #F6
      getters
        #F6 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:60)
          element: <testLibrary>::@getter::a
          inducingVariable: #F5
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      fields
        hasInitializer isConst isOriginDeclaration isStatic a
          reference: <testLibrary>::@class::A::@field::a
          firstFragment: #F2
          type: A
          constantInitializer2: expression_0
          constantInitializer: expression_1
          getter: <testLibrary>::@class::A::@getter::a
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F4
      getters
        isOriginVariable isStatic a
          reference: <testLibrary>::@class::A::@getter::a
          firstFragment: #F3
          returnType: A
          variable: <testLibrary>::@class::A::@field::a
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F5
      type: A
      constantInitializer2: expression_2
      constantInitializer: expression_3
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F6
      returnType: A
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_dotShorthand_property_unknownTypeInContext() async {
    var library = await buildLibrary(r'''
class A<T> {
  const A(B<T> b);
}

class B<T> {
  static const B<int> foo = B();
  const B();
  static B<int> bar() => B();
}

const a = A(.foo);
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
            #F3 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:15) (offset:21)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 21
              formalParameters
                #F4 requiredPositional isOriginDeclaration b (nameOffset:28) (firstTokenOffset:23) (offset:28)
                  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::b
        #F5 class B (nameOffset:41) (firstTokenOffset:35) (offset:41)
          element: <testLibrary>::@class::B
          typeParameters
            #F6 T (nameOffset:43) (firstTokenOffset:43) (offset:43)
              element: #E1 T
          fields
            #F7 hasInitializer isConst isOriginDeclaration isStatic foo (nameOffset:70) (firstTokenOffset:70) (offset:70)
              element: <testLibrary>::@class::B::@field::foo
              constantInitializer2: expression_0
                TypeQualifiedConstructorInvocation
                  constructorReference: ConstructorReference2
                    qualifier: ConstructorQualifier
                      name: B @76
                      element: <testLibrary>::@class::B
                      type: B<int>
                    element: SubstitutedConstructorElementImpl
                      baseElement: <testLibrary>::@class::B::@constructor::new
                      substitution: {T: int}
                  argumentList: ArgumentList
                    leftParenthesis: ( @77
                    rightParenthesis: ) @78
                  staticType: B<int>
              constantInitializer: expression_1
                InstanceCreationExpression
                  constructorName: ConstructorName
                    type: NamedType
                      name: B @76
                      element: <testLibrary>::@class::B
                      type: B<int>
                    element: SubstitutedConstructorElementImpl
                      baseElement: <testLibrary>::@class::B::@constructor::new
                      substitution: {T: int}
                  argumentList: ArgumentList
                    leftParenthesis: ( @77
                    rightParenthesis: ) @78
                  staticType: B<int>
              inducedGetter: #F8
          constructors
            #F9 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:83) (offset:89)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
              typeNameOffset: 89
          getters
            #F8 isComplete isOriginVariable isStatic foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:70)
              element: <testLibrary>::@class::B::@getter::foo
              inducingVariable: #F7
          methods
            #F10 isComplete isOriginDeclaration isStatic bar (nameOffset:110) (firstTokenOffset:96) (offset:110)
              element: <testLibrary>::@class::B::@method::bar
      topLevelVariables
        #F11 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:133) (firstTokenOffset:133) (offset:133)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_2
            TypeQualifiedConstructorInvocation
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: A @137
                  element: <testLibrary>::@class::A
                  type: A<int>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::A::@constructor::new
                  substitution: {T: int}
              argumentList: ArgumentList
                leftParenthesis: ( @138
                arguments2
                  DotShorthandNameExpression
                    period: . @139
                    name: foo @140
                    shorthandContext: ValidDotShorthandContextResolution
                      declaration: <testLibrary>::@class::B
                    resolution: GetterInvocationResolution
                      element: <testLibrary>::@class::B::@getter::foo
                      type: B<int>
                    staticType: B<int>
                rightParenthesis: ) @143
              staticType: A<int>
          constantInitializer: expression_3
            InstanceCreationExpression
              constructorName: ConstructorName
                type: NamedType
                  name: A @137
                  element: <testLibrary>::@class::A
                  type: A<int>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::A::@constructor::new
                  substitution: {T: int}
              argumentList: ArgumentList
                leftParenthesis: ( @138
                arguments
                  DotShorthandPropertyAccess
                    period: . @139
                    propertyName: SimpleIdentifier
                      token: foo @140
                      element: <testLibrary>::@class::B::@getter::foo
                      staticType: B<int>
                    staticType: B<int>
                rightParenthesis: ) @143
              staticType: A<int>
          inducedGetter: #F12
      getters
        #F12 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:133)
          element: <testLibrary>::@getter::a
          inducingVariable: #F11
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
          formalParameters
            #E2 requiredPositional b
              firstFragment: #F4
              type: B<T>
    isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F5
      typeParameters
        #E1 T
          firstFragment: #F6
      fields
        hasInitializer isConst isOriginDeclaration isStatic foo
          reference: <testLibrary>::@class::B::@field::foo
          firstFragment: #F7
          type: B<int>
          constantInitializer2: expression_0
          constantInitializer: expression_1
          getter: <testLibrary>::@class::B::@getter::foo
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F9
      getters
        isOriginVariable isStatic foo
          reference: <testLibrary>::@class::B::@getter::foo
          firstFragment: #F8
          returnType: B<int>
          variable: <testLibrary>::@class::B::@field::foo
      methods
        isOriginDeclaration isStatic bar
          reference: <testLibrary>::@class::B::@method::bar
          firstFragment: #F10
          returnType: B<int>
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F11
      type: A<int>
      constantInitializer2: expression_2
      constantInitializer: expression_3
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F12
      returnType: A<int>
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_dotShorthand_property_unknownTypeInContext_noDeclaration() async {
    var library = await buildLibrary(r'''
import 'dart:async';

class A<T> {
  const A(FutureOr<T> b);
}

const a = A(.foo);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        dart:async
      classes
        #F1 class A (nameOffset:28) (firstTokenOffset:22) (offset:28)
          element: <testLibrary>::@class::A
          typeParameters
            #F2 T (nameOffset:30) (firstTokenOffset:30) (offset:30)
              element: #E0 T
          constructors
            #F3 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:37) (offset:43)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 43
              formalParameters
                #F4 requiredPositional isOriginDeclaration b (nameOffset:57) (firstTokenOffset:45) (offset:57)
                  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::b
      topLevelVariables
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:70) (firstTokenOffset:70) (offset:70)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: A @74
                  element: <testLibrary>::@class::A
                  type: A<InvalidType>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::A::@constructor::new
                  substitution: {T: InvalidType}
              argumentList: ArgumentList
                leftParenthesis: ( @75
                arguments2
                  DotShorthandNameExpression
                    period: . @76
                    name: foo @77
                    shorthandContext: InvalidDotShorthandContextResolution
                    resolution: InvalidNamedReadResolution
                      recoveryElement: <null>
                    staticType: InvalidType
                rightParenthesis: ) @80
              staticType: A<InvalidType>
          constantInitializer: expression_1
            InstanceCreationExpression
              constructorName: ConstructorName
                type: NamedType
                  name: A @74
                  element: <testLibrary>::@class::A
                  type: A<InvalidType>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::A::@constructor::new
                  substitution: {T: InvalidType}
              argumentList: ArgumentList
                leftParenthesis: ( @75
                arguments
                  DotShorthandPropertyAccess
                    period: . @76
                    propertyName: SimpleIdentifier
                      token: foo @77
                      element: <null>
                      staticType: InvalidType
                    staticType: InvalidType
                rightParenthesis: ) @80
              staticType: A<InvalidType>
          inducedGetter: #F6
      getters
        #F6 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:70)
          element: <testLibrary>::@getter::a
          inducingVariable: #F5
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
          formalParameters
            #E1 requiredPositional b
              firstFragment: #F4
              type: FutureOr<T>
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F5
      type: A<InvalidType>
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F6
      returnType: A<InvalidType>
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_extensionOverride_assignment() async {
    var library = await buildLibrary(r'''
extension E<T> on T {}
const value = E<int>(0) ??= 1;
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
      topLevelVariables
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic value (nameOffset:29) (firstTokenOffset:29) (offset:29)
          element: <testLibrary>::@topLevelVariable::value
          constantInitializer2: expression_0
            IfNullAssignment
              target: InvalidExtensionOverrideAssignmentTarget
                extensionOverride: ExtensionOverride2
                  name: E @37
                  typeArguments: TypeArgumentList
                    leftBracket: < @38
                    arguments
                      NamedType
                        name: int @39
                        element: dart:core::@class::int
                        type: int
                    rightBracket: > @42
                  argumentList: ArgumentList
                    leftParenthesis: ( @43
                    arguments2
                      IntegerLiteral
                        literal: 0 @44
                        staticType: int
                    rightParenthesis: ) @45
                  element: <testLibrary>::@extension::E
                  extendedType: int
                  typeArgumentTypes
                    int
                read: InvalidReadResolution
                write: InvalidWriteResolution
              operator: ??= @47
              value: IntegerLiteral
                literal: 1 @51
                staticType: int
              staticType: dynamic
          constantInitializer: expression_1
            AssignmentExpression
              leftHandSide: ExtensionOverride
                name: E @37
                typeArguments: TypeArgumentList
                  leftBracket: < @38
                  arguments
                    NamedType
                      name: int @39
                      element: dart:core::@class::int
                      type: int
                  rightBracket: > @42
                argumentList: ArgumentList
                  leftParenthesis: ( @43
                  arguments
                    IntegerLiteral
                      literal: 0 @44
                      staticType: int
                  rightParenthesis: ) @45
                element: <testLibrary>::@extension::E
                extendedType: int
                staticType: dynamic
                typeArgumentTypes
                  int
              operator: ??= @47
              rightHandSide: IntegerLiteral
                literal: 1 @51
                staticType: int
              readElement: <null>
              readType: dynamic
              writeElement: <null>
              writeType: InvalidType
              element: <null>
              staticType: dynamic
          inducedGetter: #F4
      getters
        #F4 isComplete isOriginVariable isStatic value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
          element: <testLibrary>::@getter::value
          inducingVariable: #F3
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      extendedType: T
      onDeclaration: <null>
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer value
      reference: <testLibrary>::@topLevelVariable::value
      firstFragment: #F3
      type: dynamic
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::value
  getters
    isOriginVariable isStatic value
      reference: <testLibrary>::@getter::value
      firstFragment: #F4
      returnType: dynamic
      variable: <testLibrary>::@topLevelVariable::value
''');
  }

  test_const_extensionOverride_cascade() async {
    var library = await buildLibrary(r'''
extension E<T> on T {
  T get value => this;
}
const value = E<int>(0)..value;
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
          fields
            #F3 isOriginGetterSetter value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
              element: <testLibrary>::@extension::E::@field::value
          getters
            #F4 isComplete isOriginDeclaration value (nameOffset:30) (firstTokenOffset:24) (offset:30)
              element: <testLibrary>::@extension::E::@getter::value
      topLevelVariables
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic value (nameOffset:53) (firstTokenOffset:53) (offset:53)
          element: <testLibrary>::@topLevelVariable::value
          constantInitializer2: expression_0
            CascadeExpression
              target2: InvalidExtensionOverrideExpression
                extensionOverride: ExtensionOverride2
                  name: E @61
                  typeArguments: TypeArgumentList
                    leftBracket: < @62
                    arguments
                      NamedType
                        name: int @63
                        element: dart:core::@class::int
                        type: int
                    rightBracket: > @66
                  argumentList: ArgumentList
                    leftParenthesis: ( @67
                    arguments2
                      IntegerLiteral
                        literal: 0 @68
                        staticType: int
                    rightParenthesis: ) @69
                  element: <testLibrary>::@extension::E
                  extendedType: int
                  typeArgumentTypes
                    int
                staticType: InvalidType
              target(v1): ExtensionOverride
                name: E @61
                typeArguments: TypeArgumentList
                  leftBracket: < @62
                  arguments
                    NamedType
                      name: int @63
                      element: dart:core::@class::int
                      type: int
                  rightBracket: > @66
                argumentList: ArgumentList
                  leftParenthesis: ( @67
                  arguments
                    IntegerLiteral
                      literal: 0 @68
                      staticType: int
                  rightParenthesis: ) @69
                element: <testLibrary>::@extension::E
                extendedType: int
                staticType: dynamic
                typeArgumentTypes
                  int
              sections
                CascadeSection
                  operator: .. @70
                  body: CascadePropertyExtraction
                    name: value @72
                    resolution: GetterInvocationResolution
                      element: SubstitutedGetterElementImpl
                        baseElement: <testLibrary>::@extension::E::@getter::value
                        substitution: {T: int}
                      type: int
                    staticType: int
              cascadeSections
                PropertyAccess
                  operator: .. @70
                  propertyName: SimpleIdentifier
                    token: value @72
                    element: SubstitutedGetterElementImpl
                      baseElement: <testLibrary>::@extension::E::@getter::value
                      substitution: {T: int}
                    staticType: int
                  staticType: int
              staticType: InvalidType
          inducedGetter: #F6
      getters
        #F6 isComplete isOriginVariable isStatic value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:53)
          element: <testLibrary>::@getter::value
          inducingVariable: #F5
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      extendedType: T
      onDeclaration: <null>
      fields
        hasEnclosingTypeParameterReference isOriginGetterSetter value
          reference: <testLibrary>::@extension::E::@field::value
          firstFragment: #F3
          type: T
          getter: <testLibrary>::@extension::E::@getter::value
      getters
        hasEnclosingTypeParameterReference isOriginDeclaration value
          reference: <testLibrary>::@extension::E::@getter::value
          firstFragment: #F4
          returnType: T
          variable: <testLibrary>::@extension::E::@field::value
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer value
      reference: <testLibrary>::@topLevelVariable::value
      firstFragment: #F5
      type: InvalidType
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::value
  getters
    isOriginVariable isStatic value
      reference: <testLibrary>::@getter::value
      firstFragment: #F6
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::value
''');
  }

  test_const_extensionOverride_value() async {
    var library = await buildLibrary(r'''
extension E<T> on T {}
const value = E<int>(0);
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
      topLevelVariables
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic value (nameOffset:29) (firstTokenOffset:29) (offset:29)
          element: <testLibrary>::@topLevelVariable::value
          constantInitializer2: expression_0
            InvalidExtensionOverrideExpression
              extensionOverride: ExtensionOverride2
                name: E @37
                typeArguments: TypeArgumentList
                  leftBracket: < @38
                  arguments
                    NamedType
                      name: int @39
                      element: dart:core::@class::int
                      type: int
                  rightBracket: > @42
                argumentList: ArgumentList
                  leftParenthesis: ( @43
                  arguments2
                    IntegerLiteral
                      literal: 0 @44
                      staticType: int
                  rightParenthesis: ) @45
                element: <testLibrary>::@extension::E
                extendedType: int
                typeArgumentTypes
                  int
              staticType: InvalidType
          constantInitializer: expression_1
            ExtensionOverride
              name: E @37
              typeArguments: TypeArgumentList
                leftBracket: < @38
                arguments
                  NamedType
                    name: int @39
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @42
              argumentList: ArgumentList
                leftParenthesis: ( @43
                arguments
                  IntegerLiteral
                    literal: 0 @44
                    staticType: int
                rightParenthesis: ) @45
              element: <testLibrary>::@extension::E
              extendedType: int
              staticType: dynamic
              typeArgumentTypes
                int
          inducedGetter: #F4
      getters
        #F4 isComplete isOriginVariable isStatic value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
          element: <testLibrary>::@getter::value
          inducingVariable: #F3
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      extendedType: T
      onDeclaration: <null>
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer value
      reference: <testLibrary>::@topLevelVariable::value
      firstFragment: #F3
      type: InvalidType
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::value
  getters
    isOriginVariable isStatic value
      reference: <testLibrary>::@getter::value
      firstFragment: #F4
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::value
''');
  }

  test_const_extensionOverride_value_importPrefixed() async {
    newFile('$testPackageLibPath/a.dart', r'''
extension E<T> on T {}
''');
    var library = await buildLibrary(r'''
import 'a.dart' as p;
const value = p.E<int>(0);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart as p (nameOffset:19) (firstTokenOffset:<null>) (offset:19)
      prefixes
        <testLibraryFragment>::@prefix::p
          fragments: @19
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic value (nameOffset:28) (firstTokenOffset:28) (offset:28)
          element: <testLibrary>::@topLevelVariable::value
          constantInitializer2: expression_0
            InvalidExtensionOverrideExpression
              extensionOverride: ExtensionOverride2
                importPrefix: ImportPrefixReference
                  name: p @36
                  period: . @37
                  element: <testLibraryFragment>::@prefix::p
                name: E @38
                typeArguments: TypeArgumentList
                  leftBracket: < @39
                  arguments
                    NamedType
                      name: int @40
                      element: dart:core::@class::int
                      type: int
                  rightBracket: > @43
                argumentList: ArgumentList
                  leftParenthesis: ( @44
                  arguments2
                    IntegerLiteral
                      literal: 0 @45
                      staticType: int
                  rightParenthesis: ) @46
                element: package:test/a.dart::@extension::E
                extendedType: int
                typeArgumentTypes
                  int
              staticType: InvalidType
          constantInitializer: expression_1
            ExtensionOverride
              importPrefix: ImportPrefixReference
                name: p @36
                period: . @37
                element: <testLibraryFragment>::@prefix::p
              name: E @38
              typeArguments: TypeArgumentList
                leftBracket: < @39
                arguments
                  NamedType
                    name: int @40
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @43
              argumentList: ArgumentList
                leftParenthesis: ( @44
                arguments
                  IntegerLiteral
                    literal: 0 @45
                    staticType: int
                rightParenthesis: ) @46
              element: package:test/a.dart::@extension::E
              extendedType: int
              staticType: dynamic
              typeArgumentTypes
                int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic value (nameOffset:<null>) (firstTokenOffset:<null>) (offset:28)
          element: <testLibrary>::@getter::value
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer value
      reference: <testLibrary>::@topLevelVariable::value
      firstFragment: #F1
      type: InvalidType
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::value
  getters
    isOriginVariable isStatic value
      reference: <testLibrary>::@getter::value
      firstFragment: #F2
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::value
''');
  }

  test_const_finalField_hasConstConstructor() async {
    var library = await buildLibrary(r'''
class C {
  final int f = 42;
  const C();
}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          fields
            #F2 hasInitializer isFinal isOriginDeclaration f (nameOffset:22) (firstTokenOffset:22) (offset:22)
              element: <testLibrary>::@class::C::@field::f
              constantInitializer2: expression_0
                IntegerLiteral
                  literal: 42 @26
                  staticType: int
              inducedGetter: #F3
          constructors
            #F4 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:32) (offset:38)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
              typeNameOffset: 38
          getters
            #F3 isComplete isOriginVariable f (nameOffset:<null>) (firstTokenOffset:<null>) (offset:22)
              element: <testLibrary>::@class::C::@getter::f
              inducingVariable: #F2
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      fields
        hasInitializer isFinal isOriginDeclaration f
          reference: <testLibrary>::@class::C::@field::f
          firstFragment: #F2
          type: int
          constantInitializer2: expression_0
          getter: <testLibrary>::@class::C::@getter::f
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F4
      getters
        isOriginVariable f
          reference: <testLibrary>::@class::C::@getter::f
          firstFragment: #F3
          returnType: int
          variable: <testLibrary>::@class::C::@field::f
''');
  }

  test_const_functionCallTearOff() async {
    var library = await buildLibrary(r'''
int f(String value) => 0;
const v = (f).call;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:32) (firstTokenOffset:32) (offset:32)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            ReceiverPropertyExtraction
              receiver: ParenthesizedExpression
                leftParenthesis: ( @36
                expression2: UnqualifiedNameExpression
                  name: f @37
                  resolution: ExecutableTearOffResolution
                    element: <testLibrary>::@function::f
                    type: int Function(String)
                  staticType: int Function(String)
                rightParenthesis: ) @38
                staticType: int Function(String)
              operator: . @39
              name: call @40
              resolution: FunctionCallTearOffResolution
                type: int Function(String)
                associatedFunctionType: int Function(String)
              staticType: int Function(String)
          constantInitializer: expression_1
            PropertyAccess
              target: ParenthesizedExpression
                leftParenthesis: ( @36
                expression: SimpleIdentifier
                  token: f @37
                  element: <testLibrary>::@function::f
                  staticType: int Function(String)
                rightParenthesis: ) @38
                staticType: int Function(String)
              operator: . @39
              propertyName: SimpleIdentifier
                token: call @40
                element: <null>
                staticType: int Function(String)
              staticType: int Function(String)
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:32)
          element: <testLibrary>::@getter::v
          inducingVariable: #F1
      functions
        #F3 isComplete isOriginDeclaration isStatic f (nameOffset:4) (firstTokenOffset:0) (offset:4)
          element: <testLibrary>::@function::f
          formalParameters
            #F4 requiredPositional isOriginDeclaration value (nameOffset:13) (firstTokenOffset:6) (offset:13)
              element: <testLibrary>::@function::f::@formalParameter::value
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F1
      type: int Function(String)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F2
      returnType: int Function(String)
      variable: <testLibrary>::@topLevelVariable::v
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F3
      formalParameters
        #E0 requiredPositional value
          firstFragment: #F4
          type: String
      returnType: int
''');
  }

  test_const_functionExpression_typeArgumentTypes() async {
    var library = await buildLibrary(r'''
void f<T>(T a) {}

const void Function(int) v = f;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:44) (firstTokenOffset:44) (offset:44)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            ImplicitFunctionInstantiation
              operand: UnqualifiedNameExpression
                name: f @48
                resolution: ExecutableTearOffResolution
                  element: <testLibrary>::@function::f
                  type: void Function<T>(T)
                staticType: void Function<T>(T)
              staticType: void Function(int)
              typeArgumentTypes
                int
          constantInitializer: expression_1
            FunctionReference
              function: SimpleIdentifier
                token: f @48
                element: <testLibrary>::@function::f
                staticType: void Function<T>(T)
              staticType: void Function(int)
              typeArgumentTypes
                int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:44)
          element: <testLibrary>::@getter::v
          inducingVariable: #F1
      functions
        #F3 isComplete isOriginDeclaration isStatic f (nameOffset:5) (firstTokenOffset:0) (offset:5)
          element: <testLibrary>::@function::f
          typeParameters
            #F4 T (nameOffset:7) (firstTokenOffset:7) (offset:7)
              element: #E0 T
          formalParameters
            #F5 requiredPositional isOriginDeclaration a (nameOffset:12) (firstTokenOffset:10) (offset:12)
              element: <testLibrary>::@function::f::@formalParameter::a
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F1
      type: void Function(int)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F2
      returnType: void Function(int)
      variable: <testLibrary>::@topLevelVariable::v
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F3
      typeParameters
        #E0 T
          firstFragment: #F4
      formalParameters
        #E1 requiredPositional a
          firstFragment: #F5
          type: T
      returnType: void
''');
  }

  test_const_functionInstantiation_implicitCallTearOff() async {
    var library = await buildLibrary(r'''
class C {
  const C();
  T call<T>(T value) => value;
}
const f = C()<int>;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          constructors
            #F2 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:18)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
              typeNameOffset: 18
          methods
            #F3 isComplete isOriginDeclaration call (nameOffset:27) (firstTokenOffset:25) (offset:27)
              element: <testLibrary>::@class::C::@method::call
              typeParameters
                #F4 T (nameOffset:32) (firstTokenOffset:32) (offset:32)
                  element: #E0 T
              formalParameters
                #F5 requiredPositional isOriginDeclaration value (nameOffset:37) (firstTokenOffset:35) (offset:37)
                  element: <testLibrary>::@class::C::@method::call::@formalParameter::value
      topLevelVariables
        #F6 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic f (nameOffset:62) (firstTokenOffset:62) (offset:62)
          element: <testLibrary>::@topLevelVariable::f
          constantInitializer2: expression_0
            FunctionInstantiation
              operand: ImplicitCallTearOff
                operand: TypeQualifiedConstructorInvocation
                  constructorReference: ConstructorReference2
                    qualifier: ConstructorQualifier
                      name: C @66
                      element: <testLibrary>::@class::C
                      type: C
                    element: <testLibrary>::@class::C::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @67
                    rightParenthesis: ) @68
                  staticType: C
                element: <testLibrary>::@class::C::@method::call
                staticType: T Function<T>(T)
              typeArguments: TypeArgumentList
                leftBracket: < @69
                arguments
                  NamedType
                    name: int @70
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @73
              staticType: int Function(int)
              typeArgumentTypes
                int
          constantInitializer: expression_1
            ImplicitCallReference
              expression: InstanceCreationExpression
                constructorName: ConstructorName
                  type: NamedType
                    name: C @66
                    element: <testLibrary>::@class::C
                    type: C
                  element: <testLibrary>::@class::C::@constructor::new
                argumentList: ArgumentList
                  leftParenthesis: ( @67
                  rightParenthesis: ) @68
                staticType: C
              typeArguments: TypeArgumentList
                leftBracket: < @69
                arguments
                  NamedType
                    name: int @70
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @73
              element: <testLibrary>::@class::C::@method::call
              staticType: int Function(int)
              typeArgumentTypes
                int
          inducedGetter: #F7
      getters
        #F7 isComplete isOriginVariable isStatic f (nameOffset:<null>) (firstTokenOffset:<null>) (offset:62)
          element: <testLibrary>::@getter::f
          inducingVariable: #F6
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F2
      methods
        isOriginDeclaration call
          reference: <testLibrary>::@class::C::@method::call
          firstFragment: #F3
          typeParameters
            #E0 T
              firstFragment: #F4
          formalParameters
            #E1 requiredPositional value
              firstFragment: #F5
              type: T
          returnType: T
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer f
      reference: <testLibrary>::@topLevelVariable::f
      firstFragment: #F6
      type: int Function(int)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::f
  getters
    isOriginVariable isStatic f
      reference: <testLibrary>::@getter::f
      firstFragment: #F7
      returnType: int Function(int)
      variable: <testLibrary>::@topLevelVariable::f
''');
  }

  test_const_functionInterfaceCallTearOff() async {
    var library = await buildLibrary(r'''
int f(String value) => 0;
const Function untyped = f;
const v = (untyped).call;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic untyped (nameOffset:41) (firstTokenOffset:41) (offset:41)
          element: <testLibrary>::@topLevelVariable::untyped
          constantInitializer2: expression_0
            UnqualifiedNameExpression
              name: f @51
              resolution: ExecutableTearOffResolution
                element: <testLibrary>::@function::f
                type: int Function(String)
              staticType: int Function(String)
          constantInitializer: expression_1
            SimpleIdentifier
              token: f @51
              element: <testLibrary>::@function::f
              staticType: int Function(String)
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:60) (firstTokenOffset:60) (offset:60)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_2
            ReceiverPropertyExtraction
              receiver: ParenthesizedExpression
                leftParenthesis: ( @64
                expression2: UnqualifiedNameExpression
                  name: untyped @65
                  resolution: GetterInvocationResolution
                    element: <testLibrary>::@getter::untyped
                    type: Function
                  staticType: Function
                rightParenthesis: ) @72
                staticType: Function
              operator: . @73
              name: call @74
              resolution: FunctionInterfaceCallTearOffResolution
                type: Function
              staticType: Function
          constantInitializer: expression_3
            PropertyAccess
              target: ParenthesizedExpression
                leftParenthesis: ( @64
                expression: SimpleIdentifier
                  token: untyped @65
                  element: <testLibrary>::@getter::untyped
                  staticType: Function
                rightParenthesis: ) @72
                staticType: Function
              operator: . @73
              propertyName: SimpleIdentifier
                token: call @74
                element: <null>
                staticType: Function
              staticType: Function
          inducedGetter: #F4
      getters
        #F2 isComplete isOriginVariable isStatic untyped (nameOffset:<null>) (firstTokenOffset:<null>) (offset:41)
          element: <testLibrary>::@getter::untyped
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:60)
          element: <testLibrary>::@getter::v
          inducingVariable: #F3
      functions
        #F5 isComplete isOriginDeclaration isStatic f (nameOffset:4) (firstTokenOffset:0) (offset:4)
          element: <testLibrary>::@function::f
          formalParameters
            #F6 requiredPositional isOriginDeclaration value (nameOffset:13) (firstTokenOffset:6) (offset:13)
              element: <testLibrary>::@function::f::@formalParameter::value
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic untyped
      reference: <testLibrary>::@topLevelVariable::untyped
      firstFragment: #F1
      type: Function
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::untyped
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F3
      type: Function
      constantInitializer2: expression_2
      constantInitializer: expression_3
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic untyped
      reference: <testLibrary>::@getter::untyped
      firstFragment: #F2
      returnType: Function
      variable: <testLibrary>::@topLevelVariable::untyped
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F4
      returnType: Function
      variable: <testLibrary>::@topLevelVariable::v
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F5
      formalParameters
        #E0 requiredPositional value
          firstFragment: #F6
          type: String
      returnType: int
''');
  }

  test_const_functionReference() async {
    var library = await buildLibrary(r'''
void f<T>(T a) {}
const v = f<int>;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:24) (firstTokenOffset:24) (offset:24)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            FunctionInstantiation
              operand: UnqualifiedNameExpression
                name: f @28
                resolution: ExecutableTearOffResolution
                  element: <testLibrary>::@function::f
                  type: void Function<T>(T)
                staticType: void Function<T>(T)
              typeArguments: TypeArgumentList
                leftBracket: < @29
                arguments
                  NamedType
                    name: int @30
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @33
              staticType: void Function(int)
              typeArgumentTypes
                int
          constantInitializer: expression_1
            FunctionReference
              function: SimpleIdentifier
                token: f @28
                element: <testLibrary>::@function::f
                staticType: void Function<T>(T)
              typeArguments: TypeArgumentList
                leftBracket: < @29
                arguments
                  NamedType
                    name: int @30
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @33
              staticType: void Function(int)
              typeArgumentTypes
                int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:24)
          element: <testLibrary>::@getter::v
          inducingVariable: #F1
      functions
        #F3 isComplete isOriginDeclaration isStatic f (nameOffset:5) (firstTokenOffset:0) (offset:5)
          element: <testLibrary>::@function::f
          typeParameters
            #F4 T (nameOffset:7) (firstTokenOffset:7) (offset:7)
              element: #E0 T
          formalParameters
            #F5 requiredPositional isOriginDeclaration a (nameOffset:12) (firstTokenOffset:10) (offset:12)
              element: <testLibrary>::@function::f::@formalParameter::a
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F1
      type: void Function(int)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F2
      returnType: void Function(int)
      variable: <testLibrary>::@topLevelVariable::v
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F3
      typeParameters
        #E0 T
          firstFragment: #F4
      formalParameters
        #E1 requiredPositional a
          firstFragment: #F5
          type: T
      returnType: void
''');
  }

  test_const_implicitCallTearOff() async {
    var library = await buildLibrary(r'''
class C {
  const C();
  int call(int value) => value;
}
const int Function(int) f = C();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          constructors
            #F2 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:18)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
              typeNameOffset: 18
          methods
            #F3 isComplete isOriginDeclaration call (nameOffset:29) (firstTokenOffset:25) (offset:29)
              element: <testLibrary>::@class::C::@method::call
              formalParameters
                #F4 requiredPositional isOriginDeclaration value (nameOffset:38) (firstTokenOffset:34) (offset:38)
                  element: <testLibrary>::@class::C::@method::call::@formalParameter::value
      topLevelVariables
        #F5 hasInitializer isConst isOriginDeclaration isStatic f (nameOffset:81) (firstTokenOffset:81) (offset:81)
          element: <testLibrary>::@topLevelVariable::f
          constantInitializer2: expression_0
            ImplicitCallTearOff
              operand: TypeQualifiedConstructorInvocation
                constructorReference: ConstructorReference2
                  qualifier: ConstructorQualifier
                    name: C @85
                    element: <testLibrary>::@class::C
                    type: C
                  element: <testLibrary>::@class::C::@constructor::new
                argumentList: ArgumentList
                  leftParenthesis: ( @86
                  rightParenthesis: ) @87
                staticType: C
              element: <testLibrary>::@class::C::@method::call
              staticType: int Function(int)
          constantInitializer: expression_1
            ImplicitCallReference
              expression: InstanceCreationExpression
                constructorName: ConstructorName
                  type: NamedType
                    name: C @85
                    element: <testLibrary>::@class::C
                    type: C
                  element: <testLibrary>::@class::C::@constructor::new
                argumentList: ArgumentList
                  leftParenthesis: ( @86
                  rightParenthesis: ) @87
                staticType: C
              element: <testLibrary>::@class::C::@method::call
              staticType: int Function(int)
          inducedGetter: #F6
      getters
        #F6 isComplete isOriginVariable isStatic f (nameOffset:<null>) (firstTokenOffset:<null>) (offset:81)
          element: <testLibrary>::@getter::f
          inducingVariable: #F5
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F2
      methods
        isOriginDeclaration call
          reference: <testLibrary>::@class::C::@method::call
          firstFragment: #F3
          formalParameters
            #E0 requiredPositional value
              firstFragment: #F4
              type: int
          returnType: int
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic f
      reference: <testLibrary>::@topLevelVariable::f
      firstFragment: #F5
      type: int Function(int)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::f
  getters
    isOriginVariable isStatic f
      reference: <testLibrary>::@getter::f
      firstFragment: #F6
      returnType: int Function(int)
      variable: <testLibrary>::@topLevelVariable::f
''');
  }

  test_const_implicitCallTearOff_generic() async {
    var library = await buildLibrary(r'''
class C {
  const C();
  T call<T>(T value) => value;
}
const int Function(int) f = C();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          constructors
            #F2 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:18)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
              typeNameOffset: 18
          methods
            #F3 isComplete isOriginDeclaration call (nameOffset:27) (firstTokenOffset:25) (offset:27)
              element: <testLibrary>::@class::C::@method::call
              typeParameters
                #F4 T (nameOffset:32) (firstTokenOffset:32) (offset:32)
                  element: #E0 T
              formalParameters
                #F5 requiredPositional isOriginDeclaration value (nameOffset:37) (firstTokenOffset:35) (offset:37)
                  element: <testLibrary>::@class::C::@method::call::@formalParameter::value
      topLevelVariables
        #F6 hasInitializer isConst isOriginDeclaration isStatic f (nameOffset:80) (firstTokenOffset:80) (offset:80)
          element: <testLibrary>::@topLevelVariable::f
          constantInitializer2: expression_0
            ImplicitFunctionInstantiation
              operand: ImplicitCallTearOff
                operand: TypeQualifiedConstructorInvocation
                  constructorReference: ConstructorReference2
                    qualifier: ConstructorQualifier
                      name: C @84
                      element: <testLibrary>::@class::C
                      type: C
                    element: <testLibrary>::@class::C::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @85
                    rightParenthesis: ) @86
                  staticType: C
                element: <testLibrary>::@class::C::@method::call
                staticType: T Function<T>(T)
              staticType: int Function(int)
              typeArgumentTypes
                int
          constantInitializer: expression_1
            ImplicitCallReference
              expression: InstanceCreationExpression
                constructorName: ConstructorName
                  type: NamedType
                    name: C @84
                    element: <testLibrary>::@class::C
                    type: C
                  element: <testLibrary>::@class::C::@constructor::new
                argumentList: ArgumentList
                  leftParenthesis: ( @85
                  rightParenthesis: ) @86
                staticType: C
              element: <testLibrary>::@class::C::@method::call
              staticType: int Function(int)
              typeArgumentTypes
                int
          inducedGetter: #F7
      getters
        #F7 isComplete isOriginVariable isStatic f (nameOffset:<null>) (firstTokenOffset:<null>) (offset:80)
          element: <testLibrary>::@getter::f
          inducingVariable: #F6
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F2
      methods
        isOriginDeclaration call
          reference: <testLibrary>::@class::C::@method::call
          firstFragment: #F3
          typeParameters
            #E0 T
              firstFragment: #F4
          formalParameters
            #E1 requiredPositional value
              firstFragment: #F5
              type: T
          returnType: T
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic f
      reference: <testLibrary>::@topLevelVariable::f
      firstFragment: #F6
      type: int Function(int)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::f
  getters
    isOriginVariable isStatic f
      reference: <testLibrary>::@getter::f
      firstFragment: #F7
      returnType: int Function(int)
      variable: <testLibrary>::@topLevelVariable::f
''');
  }

  test_const_implicitFunctionInstantiation_constructor() async {
    var library = await buildLibrary(r'''
class C<T> {
  C(T value);
}
const C<int> Function(int) f = C.new;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          typeParameters
            #F2 T (nameOffset:8) (firstTokenOffset:8) (offset:8)
              element: #E0 T
          constructors
            #F3 isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:15) (offset:15)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
              typeNameOffset: 15
              formalParameters
                #F4 requiredPositional isOriginDeclaration value (nameOffset:19) (firstTokenOffset:17) (offset:19)
                  element: <testLibrary>::@class::C::@constructor::new::@formalParameter::value
      topLevelVariables
        #F5 hasInitializer isConst isOriginDeclaration isStatic f (nameOffset:56) (firstTokenOffset:56) (offset:56)
          element: <testLibrary>::@topLevelVariable::f
          constantInitializer2: expression_0
            ImplicitFunctionInstantiation
              operand: ConstructorTearOff
                qualifier: ConstructorQualifier
                  name: C @60
                  element: <testLibrary>::@class::C
                  type: C<dynamic>
                selector: ConstructorSelector
                  period: . @61
                  name2: new @62
                element: <testLibrary>::@class::C::@constructor::new
                staticType: C<T> Function<T>(T)
              staticType: C<int> Function(int)
              typeArgumentTypes
                int
          constantInitializer: expression_1
            ConstructorReference
              constructorName: ConstructorName
                type: NamedType
                  name: C @60
                  element: <testLibrary>::@class::C
                  type: null
                period: . @61
                name: SimpleIdentifier
                  token: new @62
                  element: SubstitutedConstructorElementImpl
                    baseElement: <testLibrary>::@class::C::@constructor::new
                    substitution: {T: int}
                  staticType: null
                  tearOffTypeArgumentTypes
                    int
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::C::@constructor::new
                  substitution: {T: int}
              staticType: C<int> Function(int)
          inducedGetter: #F6
      getters
        #F6 isComplete isOriginVariable isStatic f (nameOffset:<null>) (firstTokenOffset:<null>) (offset:56)
          element: <testLibrary>::@getter::f
          inducingVariable: #F5
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isOriginDeclaration new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F3
          formalParameters
            #E1 requiredPositional value
              firstFragment: #F4
              type: T
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic f
      reference: <testLibrary>::@topLevelVariable::f
      firstFragment: #F5
      type: C<int> Function(int)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::f
  getters
    isOriginVariable isStatic f
      reference: <testLibrary>::@getter::f
      firstFragment: #F6
      returnType: C<int> Function(int)
      variable: <testLibrary>::@topLevelVariable::f
''');
  }

  test_const_implicitFunctionInstantiation_legacy() async {
    var library = await buildLibrary(r'''
// %before-language-feature: constructor-tearoffs
T id<T>(T value) => value;
const int Function(int) f = id;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic f (nameOffset:67) (firstTokenOffset:67) (offset:67)
          element: <testLibrary>::@topLevelVariable::f
          constantInitializer2: expression_0
            ImplicitFunctionInstantiation
              operand: UnqualifiedNameExpression
                name: id @71
                resolution: ExecutableTearOffResolution
                  element: <testLibrary>::@function::id
                  type: T Function<T>(T)
                staticType: T Function<T>(T)
              staticType: int Function(int)
              typeArgumentTypes
                int
          constantInitializer: expression_1
            SimpleIdentifier
              token: id @71
              element: <testLibrary>::@function::id
              staticType: int Function(int)
              tearOffTypeArgumentTypes
                int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic f (nameOffset:<null>) (firstTokenOffset:<null>) (offset:67)
          element: <testLibrary>::@getter::f
          inducingVariable: #F1
      functions
        #F3 isComplete isOriginDeclaration isStatic id (nameOffset:18) (firstTokenOffset:16) (offset:18)
          element: <testLibrary>::@function::id
          typeParameters
            #F4 T (nameOffset:21) (firstTokenOffset:21) (offset:21)
              element: #E0 T
          formalParameters
            #F5 requiredPositional isOriginDeclaration value (nameOffset:26) (firstTokenOffset:24) (offset:26)
              element: <testLibrary>::@function::id::@formalParameter::value
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic f
      reference: <testLibrary>::@topLevelVariable::f
      firstFragment: #F1
      type: int Function(int)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::f
  getters
    isOriginVariable isStatic f
      reference: <testLibrary>::@getter::f
      firstFragment: #F2
      returnType: int Function(int)
      variable: <testLibrary>::@topLevelVariable::f
  functions
    isOriginDeclaration isStatic id
      reference: <testLibrary>::@function::id
      firstFragment: #F3
      typeParameters
        #E0 T
          firstFragment: #F4
      formalParameters
        #E1 requiredPositional value
          firstFragment: #F5
          type: T
      returnType: T
''');
  }

  test_const_indexExpression() async {
    var library = await buildLibrary(r'''
const a = [0];
const b = 0;
const c = a[b];
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            ListLiteral
              leftBracket: [ @10
              elements2
                IntegerLiteral
                  literal: 0 @11
                  staticType: int
              rightBracket: ] @12
              staticType: List<int>
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:21) (firstTokenOffset:21) (offset:21)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_1
            IntegerLiteral
              literal: 0 @25
              staticType: int
          inducedGetter: #F4
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic c (nameOffset:34) (firstTokenOffset:34) (offset:34)
          element: <testLibrary>::@topLevelVariable::c
          constantInitializer2: expression_2
            ReceiverIndexExpression
              receiver: UnqualifiedNameExpression
                name: a @38
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@getter::a
                  type: List<int>
                staticType: List<int>
              leftBracket: [ @39
              index: UnqualifiedNameExpression
                name: b @40
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@getter::b
                  type: int
                staticType: int
              rightBracket: ] @41
              resolution: MethodIndexReadResolution
                element: SubstitutedMethodElementImpl
                  baseElement: dart:core::@class::List::@method::[]
                  substitution: {E: int}
                type: int
              staticType: int
          constantInitializer: expression_3
            IndexExpression
              target: SimpleIdentifier
                token: a @38
                element: <testLibrary>::@getter::a
                staticType: List<int>
              leftBracket: [ @39
              index: SimpleIdentifier
                token: b @40
                element: <testLibrary>::@getter::b
                staticType: int
              rightBracket: ] @41
              element: SubstitutedMethodElementImpl
                baseElement: dart:core::@class::List::@method::[]
                substitution: {E: int}
              staticType: int
          inducedGetter: #F6
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:21)
          element: <testLibrary>::@getter::b
          inducingVariable: #F3
        #F6 isComplete isOriginVariable isStatic c (nameOffset:<null>) (firstTokenOffset:<null>) (offset:34)
          element: <testLibrary>::@getter::c
          inducingVariable: #F5
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: List<int>
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F3
      type: int
      constantInitializer2: expression_1
      getter: <testLibrary>::@getter::b
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer c
      reference: <testLibrary>::@topLevelVariable::c
      firstFragment: #F5
      type: int
      constantInitializer2: expression_2
      constantInitializer: expression_3
      getter: <testLibrary>::@getter::c
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: List<int>
      variable: <testLibrary>::@topLevelVariable::a
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F4
      returnType: int
      variable: <testLibrary>::@topLevelVariable::b
    isOriginVariable isStatic c
      reference: <testLibrary>::@getter::c
      firstFragment: #F6
      returnType: int
      variable: <testLibrary>::@topLevelVariable::c
''');
  }

  test_const_indexExpression_nullAware() async {
    var library = await buildLibrary(r'''
const List<int>? a = [0];
const b = 0;
const c = a?[b];
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:17) (firstTokenOffset:17) (offset:17)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            ListLiteral
              leftBracket: [ @21
              elements2
                IntegerLiteral
                  literal: 0 @22
                  staticType: int
              rightBracket: ] @23
              staticType: List<int>
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:32) (firstTokenOffset:32) (offset:32)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_1
            IntegerLiteral
              literal: 0 @36
              staticType: int
          inducedGetter: #F4
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic c (nameOffset:45) (firstTokenOffset:45) (offset:45)
          element: <testLibrary>::@topLevelVariable::c
          constantInitializer2: expression_2
            ReceiverIndexExpression
              receiver: UnqualifiedNameExpression
                name: a @49
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@getter::a
                  type: List<int>?
                staticType: List<int>?
              question: ? @50
              leftBracket: [ @51
              index: UnqualifiedNameExpression
                name: b @52
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@getter::b
                  type: int
                staticType: int
              rightBracket: ] @53
              resolution: MethodIndexReadResolution
                element: SubstitutedMethodElementImpl
                  baseElement: dart:core::@class::List::@method::[]
                  substitution: {E: int}
                type: int?
              staticType: int?
          constantInitializer: expression_3
            IndexExpression
              target: SimpleIdentifier
                token: a @49
                element: <testLibrary>::@getter::a
                staticType: List<int>?
              question: ? @50
              leftBracket: [ @51
              index: SimpleIdentifier
                token: b @52
                element: <testLibrary>::@getter::b
                staticType: int
              rightBracket: ] @53
              element: SubstitutedMethodElementImpl
                baseElement: dart:core::@class::List::@method::[]
                substitution: {E: int}
              staticType: int?
          inducedGetter: #F6
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:17)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:32)
          element: <testLibrary>::@getter::b
          inducingVariable: #F3
        #F6 isComplete isOriginVariable isStatic c (nameOffset:<null>) (firstTokenOffset:<null>) (offset:45)
          element: <testLibrary>::@getter::c
          inducingVariable: #F5
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: List<int>?
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F3
      type: int
      constantInitializer2: expression_1
      getter: <testLibrary>::@getter::b
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer c
      reference: <testLibrary>::@topLevelVariable::c
      firstFragment: #F5
      type: int?
      constantInitializer2: expression_2
      constantInitializer: expression_3
      getter: <testLibrary>::@getter::c
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: List<int>?
      variable: <testLibrary>::@topLevelVariable::a
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F4
      returnType: int
      variable: <testLibrary>::@topLevelVariable::b
    isOriginVariable isStatic c
      reference: <testLibrary>::@getter::c
      firstFragment: #F6
      returnType: int?
      variable: <testLibrary>::@topLevelVariable::c
''');
  }

  test_const_inference_downward_list() async {
    var library = await buildLibrary(r'''
class P<T> {
  const P();
}

class P1<T> extends P<T> {
  const P1();
}

class P2<T> extends P<T> {
  const P2();
}

const List<P> values = [P1(), P2<int>()];
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class P (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::P
          typeParameters
            #F2 T (nameOffset:8) (firstTokenOffset:8) (offset:8)
              element: #E0 T
          constructors
            #F3 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:15) (offset:21)
              element: <testLibrary>::@class::P::@constructor::new
              typeName: P
              typeNameOffset: 21
        #F4 hasExtendsClause class P1 (nameOffset:35) (firstTokenOffset:29) (offset:35)
          element: <testLibrary>::@class::P1
          typeParameters
            #F5 T (nameOffset:38) (firstTokenOffset:38) (offset:38)
              element: #E1 T
          constructors
            #F6 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:58) (offset:64)
              element: <testLibrary>::@class::P1::@constructor::new
              typeName: P1
              typeNameOffset: 64
        #F7 hasExtendsClause class P2 (nameOffset:79) (firstTokenOffset:73) (offset:79)
          element: <testLibrary>::@class::P2
          typeParameters
            #F8 T (nameOffset:82) (firstTokenOffset:82) (offset:82)
              element: #E2 T
          constructors
            #F9 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:102) (offset:108)
              element: <testLibrary>::@class::P2::@constructor::new
              typeName: P2
              typeNameOffset: 108
      topLevelVariables
        #F10 hasInitializer isConst isOriginDeclaration isStatic values (nameOffset:131) (firstTokenOffset:131) (offset:131)
          element: <testLibrary>::@topLevelVariable::values
          constantInitializer2: expression_0
            ListLiteral
              leftBracket: [ @140
              elements2
                TypeQualifiedConstructorInvocation
                  constructorReference: ConstructorReference2
                    qualifier: ConstructorQualifier
                      name: P1 @141
                      element: <testLibrary>::@class::P1
                      type: P1<dynamic>
                    element: SubstitutedConstructorElementImpl
                      baseElement: <testLibrary>::@class::P1::@constructor::new
                      substitution: {T: dynamic}
                  argumentList: ArgumentList
                    leftParenthesis: ( @143
                    rightParenthesis: ) @144
                  staticType: P1<dynamic>
                TypeQualifiedConstructorInvocation
                  constructorReference: ConstructorReference2
                    qualifier: ConstructorQualifier
                      name: P2 @147
                      typeArguments: TypeArgumentList
                        leftBracket: < @149
                        arguments
                          NamedType
                            name: int @150
                            element: dart:core::@class::int
                            type: int
                        rightBracket: > @153
                      element: <testLibrary>::@class::P2
                      type: P2<int>
                    element: SubstitutedConstructorElementImpl
                      baseElement: <testLibrary>::@class::P2::@constructor::new
                      substitution: {T: int}
                  argumentList: ArgumentList
                    leftParenthesis: ( @154
                    rightParenthesis: ) @155
                  staticType: P2<int>
              elements(v1)
                InstanceCreationExpression
                  constructorName: ConstructorName
                    type: NamedType
                      name: P1 @141
                      element: <testLibrary>::@class::P1
                      type: P1<dynamic>
                    element: SubstitutedConstructorElementImpl
                      baseElement: <testLibrary>::@class::P1::@constructor::new
                      substitution: {T: dynamic}
                  argumentList: ArgumentList
                    leftParenthesis: ( @143
                    rightParenthesis: ) @144
                  staticType: P1<dynamic>
                InstanceCreationExpression
                  constructorName: ConstructorName
                    type: NamedType
                      name: P2 @147
                      typeArguments: TypeArgumentList
                        leftBracket: < @149
                        arguments
                          NamedType
                            name: int @150
                            element: dart:core::@class::int
                            type: int
                        rightBracket: > @153
                      element: <testLibrary>::@class::P2
                      type: P2<int>
                    element: SubstitutedConstructorElementImpl
                      baseElement: <testLibrary>::@class::P2::@constructor::new
                      substitution: {T: int}
                  argumentList: ArgumentList
                    leftParenthesis: ( @154
                    rightParenthesis: ) @155
                  staticType: P2<int>
              rightBracket: ] @156
              staticType: List<P<dynamic>>
          inducedGetter: #F11
      getters
        #F11 isComplete isOriginVariable isStatic values (nameOffset:<null>) (firstTokenOffset:<null>) (offset:131)
          element: <testLibrary>::@getter::values
          inducingVariable: #F10
  classes
    isSimplyBounded class P
      reference: <testLibrary>::@class::P
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::P::@constructor::new
          firstFragment: #F3
    isSimplyBounded class P1
      reference: <testLibrary>::@class::P1
      firstFragment: #F4
      typeParameters
        #E1 T
          firstFragment: #F5
      supertype: P<T>
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::P1::@constructor::new
          firstFragment: #F6
          superConstructor: SubstitutedConstructorElementImpl
            baseElement: <testLibrary>::@class::P::@constructor::new
            substitution: {T: T}
    isSimplyBounded class P2
      reference: <testLibrary>::@class::P2
      firstFragment: #F7
      typeParameters
        #E2 T
          firstFragment: #F8
      supertype: P<T>
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::P2::@constructor::new
          firstFragment: #F9
          superConstructor: SubstitutedConstructorElementImpl
            baseElement: <testLibrary>::@class::P::@constructor::new
            substitution: {T: T}
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic values
      reference: <testLibrary>::@topLevelVariable::values
      firstFragment: #F10
      type: List<P<dynamic>>
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::values
  getters
    isOriginVariable isStatic values
      reference: <testLibrary>::@getter::values
      firstFragment: #F11
      returnType: List<P<dynamic>>
      variable: <testLibrary>::@topLevelVariable::values
''');
  }

  test_const_invalid_field_const() async {
    var library = await buildLibrary(r'''
class C {
  static const f = 1 + foo();
}

int foo() => 42;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          fields
            #F2 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic f (nameOffset:25) (firstTokenOffset:25) (offset:25)
              element: <testLibrary>::@class::C::@field::f
              constantInitializer2: expression_0
                BinaryOperatorInvocation
                  leftOperand: IntegerLiteral
                    literal: 1 @29
                    staticType: int
                  operator: + @31
                  rightOperand: UnqualifiedFunctionInvocation
                    name: foo @33
                    argumentList: ArgumentList
                      leftParenthesis: ( @36
                      rightParenthesis: ) @37
                    resolution: ExecutableInvocationResolution
                      element: <testLibrary>::@function::foo
                      invokeType: int Function()
                      type: int
                    staticType: int
                  binaryOperator: add
                  element: dart:core::@class::num::@method::+
                  staticType: int
              constantInitializer: expression_1
                BinaryExpression
                  leftOperand: IntegerLiteral
                    literal: 1 @29
                    staticType: int
                  operator: + @31
                  rightOperand: MethodInvocation
                    methodName: SimpleIdentifier
                      token: foo @33
                      element: <testLibrary>::@function::foo
                      staticType: int Function()
                    argumentList: ArgumentList
                      leftParenthesis: ( @36
                      rightParenthesis: ) @37
                    staticInvokeType: int Function()
                    staticType: int
                  element: dart:core::@class::num::@method::+
                  staticInvokeType: num Function(num)
                  staticType: int
              inducedGetter: #F3
          constructors
            #F4 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
          getters
            #F3 isComplete isOriginVariable isStatic f (nameOffset:<null>) (firstTokenOffset:<null>) (offset:25)
              element: <testLibrary>::@class::C::@getter::f
              inducingVariable: #F2
      functions
        #F5 isComplete isOriginDeclaration isStatic foo (nameOffset:47) (firstTokenOffset:43) (offset:47)
          element: <testLibrary>::@function::foo
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      fields
        hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer f
          reference: <testLibrary>::@class::C::@field::f
          firstFragment: #F2
          type: int
          constantInitializer2: expression_0
          constantInitializer: expression_1
          getter: <testLibrary>::@class::C::@getter::f
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F4
      getters
        isOriginVariable isStatic f
          reference: <testLibrary>::@class::C::@getter::f
          firstFragment: #F3
          returnType: int
          variable: <testLibrary>::@class::C::@field::f
  functions
    isOriginDeclaration isStatic foo
      reference: <testLibrary>::@function::foo
      firstFragment: #F5
      returnType: int
''');
  }

  test_const_invalid_field_final() async {
    var library = await buildLibrary(r'''
class C {
  final f = 1 + foo();
}

int foo() => 42;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          fields
            #F2 hasImplicitType hasInitializer isFinal isOriginDeclaration f (nameOffset:18) (firstTokenOffset:18) (offset:18)
              element: <testLibrary>::@class::C::@field::f
              inducedGetter: #F3
          constructors
            #F4 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
          getters
            #F3 isComplete isOriginVariable f (nameOffset:<null>) (firstTokenOffset:<null>) (offset:18)
              element: <testLibrary>::@class::C::@getter::f
              inducingVariable: #F2
      functions
        #F5 isComplete isOriginDeclaration isStatic foo (nameOffset:40) (firstTokenOffset:36) (offset:40)
          element: <testLibrary>::@function::foo
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      fields
        hasImplicitType hasInitializer isFinal isOriginDeclaration isTypeInferredFromInitializer f
          reference: <testLibrary>::@class::C::@field::f
          firstFragment: #F2
          type: int
          getter: <testLibrary>::@class::C::@getter::f
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F4
      getters
        isOriginVariable f
          reference: <testLibrary>::@class::C::@getter::f
          firstFragment: #F3
          returnType: int
          variable: <testLibrary>::@class::C::@field::f
  functions
    isOriginDeclaration isStatic foo
      reference: <testLibrary>::@function::foo
      firstFragment: #F5
      returnType: int
''');
  }

  test_const_invalid_functionExpression() async {
    var library = await buildLibrary(r'''
const v = () {
  return 0;
};
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            UnqualifiedNameExpression
              name: _notSerializableExpression @-1
              resolution: <null>
              staticType: null
          constantInitializer: expression_1
            SimpleIdentifier
              token: _notSerializableExpression @-1
              element: <null>
              staticType: null
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::v
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F1
      type: int Function()
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F2
      returnType: int Function()
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_invalid_functionExpression_assertInitializer() async {
    var library = await buildLibrary(r'''
class A {
  const A() : assert((() => true)());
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
            #F2 isComplete isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:18)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 18
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
          constantInitializers
            AssertInitializer
              assertKeyword: assert @24
              leftParenthesis: ( @30
              condition2: UnqualifiedNameExpression
                name: _notSerializableExpression @-1
                resolution: <null>
                staticType: null
              condition(v1): SimpleIdentifier
                token: _notSerializableExpression @-1
                element: <null>
                staticType: null
              rightParenthesis: ) @45
''');
  }

  test_const_invalid_functionExpression_assertInitializer_message() async {
    var library = await buildLibrary(r'''
class A {
  const A() : assert(b, () => 0);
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
            #F2 isComplete isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:18)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 18
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
          constantInitializers
            AssertInitializer
              assertKeyword: assert @24
              leftParenthesis: ( @30
              condition2: UnqualifiedNameExpression
                name: b @31
                resolution: InvalidNamedReadResolution
                  recoveryElement: <null>
                staticType: InvalidType
              condition(v1): SimpleIdentifier
                token: b @31
                element: <null>
                staticType: InvalidType
              comma: , @32
              message2: UnqualifiedNameExpression
                name: _notSerializableExpression @-1
                resolution: <null>
                staticType: null
              message(v1): SimpleIdentifier
                token: _notSerializableExpression @-1
                element: <null>
                staticType: null
              rightParenthesis: ) @41
''');
  }

  test_const_invalid_functionExpression_assertInitializer_nextInitializer() async {
    var library = await buildLibrary(r'''
class A {
  final int b;
  const A() : assert(() {} != null), b = 1;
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
          fields
            #F2 isFinal isOriginDeclaration b (nameOffset:22) (firstTokenOffset:22) (offset:22)
              element: <testLibrary>::@class::A::@field::b
              inducedGetter: #F3
          constructors
            #F4 isComplete isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:27) (offset:33)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 33
          getters
            #F3 isComplete isOriginVariable b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:22)
              element: <testLibrary>::@class::A::@getter::b
              inducingVariable: #F2
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      fields
        isFinal isOriginDeclaration b
          reference: <testLibrary>::@class::A::@field::b
          firstFragment: #F2
          type: int
          getter: <testLibrary>::@class::A::@getter::b
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F4
          constantInitializers
            AssertInitializer
              assertKeyword: assert @39
              leftParenthesis: ( @45
              condition2: UnqualifiedNameExpression
                name: _notSerializableExpression @-1
                resolution: <null>
                staticType: null
              condition(v1): SimpleIdentifier
                token: _notSerializableExpression @-1
                element: <null>
                staticType: null
              rightParenthesis: ) @59
            ConstructorFieldInitializer
              fieldName2: b @62
              fieldName(v1): SimpleIdentifier
                token: b @62
                element: <testLibrary>::@class::A::@field::b
                staticType: null
              equals: = @64
              expression2: IntegerLiteral
                literal: 1 @66
                staticType: int
              fieldElement: <testLibrary>::@class::A::@field::b
      getters
        isOriginVariable b
          reference: <testLibrary>::@class::A::@getter::b
          firstFragment: #F3
          returnType: int
          variable: <testLibrary>::@class::A::@field::b
''');
  }

  test_const_invalid_functionExpression_constructorFieldInitializer() async {
    var library = await buildLibrary(r'''
class A {
  final Object? foo;
  const A() : foo = (() => 0);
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
          fields
            #F2 isFinal isOriginDeclaration foo (nameOffset:26) (firstTokenOffset:26) (offset:26)
              element: <testLibrary>::@class::A::@field::foo
              inducedGetter: #F3
          constructors
            #F4 isComplete isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:33) (offset:39)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 39
          getters
            #F3 isComplete isOriginVariable foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:26)
              element: <testLibrary>::@class::A::@getter::foo
              inducingVariable: #F2
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      fields
        isFinal isOriginDeclaration foo
          reference: <testLibrary>::@class::A::@field::foo
          firstFragment: #F2
          type: Object?
          getter: <testLibrary>::@class::A::@getter::foo
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F4
          constantInitializers
            ConstructorFieldInitializer
              fieldName2: foo @45
              fieldName(v1): SimpleIdentifier
                token: foo @45
                element: <testLibrary>::@class::A::@field::foo
                staticType: null
              equals: = @49
              expression2: UnqualifiedNameExpression
                name: _notSerializableExpression @-1
                resolution: <null>
                staticType: null
              expression(v1): SimpleIdentifier
                token: _notSerializableExpression @-1
                element: <null>
                staticType: null
              fieldElement: <testLibrary>::@class::A::@field::foo
      getters
        isOriginVariable foo
          reference: <testLibrary>::@class::A::@getter::foo
          firstFragment: #F3
          returnType: Object?
          variable: <testLibrary>::@class::A::@field::foo
''');
  }

  test_const_invalid_functionExpression_constructorFieldInitializer_nextInitializer() async {
    var library = await buildLibrary(r'''
class A {
  final Object a;
  final int b;
  const A() : a = (() {}), b = 1;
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
          fields
            #F2 isFinal isOriginDeclaration a (nameOffset:25) (firstTokenOffset:25) (offset:25)
              element: <testLibrary>::@class::A::@field::a
              inducedGetter: #F3
            #F4 isFinal isOriginDeclaration b (nameOffset:40) (firstTokenOffset:40) (offset:40)
              element: <testLibrary>::@class::A::@field::b
              inducedGetter: #F5
          constructors
            #F6 isComplete isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:45) (offset:51)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 51
          getters
            #F3 isComplete isOriginVariable a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:25)
              element: <testLibrary>::@class::A::@getter::a
              inducingVariable: #F2
            #F5 isComplete isOriginVariable b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:40)
              element: <testLibrary>::@class::A::@getter::b
              inducingVariable: #F4
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      fields
        isFinal isOriginDeclaration a
          reference: <testLibrary>::@class::A::@field::a
          firstFragment: #F2
          type: Object
          getter: <testLibrary>::@class::A::@getter::a
        isFinal isOriginDeclaration b
          reference: <testLibrary>::@class::A::@field::b
          firstFragment: #F4
          type: int
          getter: <testLibrary>::@class::A::@getter::b
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F6
          constantInitializers
            ConstructorFieldInitializer
              fieldName2: a @57
              fieldName(v1): SimpleIdentifier
                token: a @57
                element: <testLibrary>::@class::A::@field::a
                staticType: null
              equals: = @59
              expression2: UnqualifiedNameExpression
                name: _notSerializableExpression @-1
                resolution: <null>
                staticType: null
              expression(v1): SimpleIdentifier
                token: _notSerializableExpression @-1
                element: <null>
                staticType: null
              fieldElement: <testLibrary>::@class::A::@field::a
            ConstructorFieldInitializer
              fieldName2: b @70
              fieldName(v1): SimpleIdentifier
                token: b @70
                element: <testLibrary>::@class::A::@field::b
                staticType: null
              equals: = @72
              expression2: IntegerLiteral
                literal: 1 @74
                staticType: int
              fieldElement: <testLibrary>::@class::A::@field::b
      getters
        isOriginVariable a
          reference: <testLibrary>::@class::A::@getter::a
          firstFragment: #F3
          returnType: Object
          variable: <testLibrary>::@class::A::@field::a
        isOriginVariable b
          reference: <testLibrary>::@class::A::@getter::b
          firstFragment: #F5
          returnType: int
          variable: <testLibrary>::@class::A::@field::b
''');
  }

  test_const_invalid_functionExpression_nested() async {
    var library = await buildLibrary(r'''
const v =
    () {
      return 0;
    } +
    2;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            UnqualifiedNameExpression
              name: _notSerializableExpression @-1
              resolution: <null>
              staticType: null
          constantInitializer: expression_1
            SimpleIdentifier
              token: _notSerializableExpression @-1
              element: <null>
              staticType: null
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::v
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F1
      type: InvalidType
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F2
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_invalid_functionExpression_redirectingConstructorInvocation() async {
    var library = await buildLibrary(r'''
class A {
  const A(Object a, Object b);
  const A.named() : this(0, () => 0);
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
            #F2 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:18)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 18
              formalParameters
                #F3 requiredPositional isOriginDeclaration a (nameOffset:27) (firstTokenOffset:20) (offset:27)
                  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
                #F4 requiredPositional isOriginDeclaration b (nameOffset:37) (firstTokenOffset:30) (offset:37)
                  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::b
            #F5 isComplete isConst isOriginDeclaration isRedirecting named (nameOffset:51) (firstTokenOffset:43) (offset:51)
              element: <testLibrary>::@class::A::@constructor::named
              typeName: A
              typeNameOffset: 49
              periodOffset: 50
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
          formalParameters
            #E0 requiredPositional a
              firstFragment: #F3
              type: Object
            #E1 requiredPositional b
              firstFragment: #F4
              type: Object
        isConst isOriginDeclaration isRedirecting named
          reference: <testLibrary>::@class::A::@constructor::named
          firstFragment: #F5
          constantInitializers
            RedirectingConstructorInvocation
              thisKeyword: this @61
              argumentList: ArgumentList
                leftParenthesis: ( @65
                arguments2
                  IntegerLiteral
                    literal: 0 @66
                    staticType: int
                  UnqualifiedNameExpression
                    name: _notSerializableExpression @-1
                    resolution: <null>
                    staticType: null
                arguments(v1)
                  IntegerLiteral
                    literal: 0 @66
                    staticType: int
                  SimpleIdentifier
                    token: _notSerializableExpression @-1
                    element: <null>
                    staticType: null
                rightParenthesis: ) @76
              element: <testLibrary>::@class::A::@constructor::new
          redirectedConstructor: <testLibrary>::@class::A::@constructor::new
''');
  }

  test_const_invalid_functionExpression_superConstructorInvocation() async {
    var library = await buildLibrary(r'''
class A {
  const A(Object a, Object b);
}

class B extends A {
  const B() : super(0, () => 0);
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
            #F2 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:18)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 18
              formalParameters
                #F3 requiredPositional isOriginDeclaration a (nameOffset:27) (firstTokenOffset:20) (offset:27)
                  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
                #F4 requiredPositional isOriginDeclaration b (nameOffset:37) (firstTokenOffset:30) (offset:37)
                  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::b
        #F5 hasExtendsClause class B (nameOffset:50) (firstTokenOffset:44) (offset:50)
          element: <testLibrary>::@class::B
          constructors
            #F6 isComplete isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:66) (offset:72)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
              typeNameOffset: 72
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
          formalParameters
            #E0 requiredPositional a
              firstFragment: #F3
              type: Object
            #E1 requiredPositional b
              firstFragment: #F4
              type: Object
    isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F5
      supertype: A
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F6
          constantInitializers
            SuperConstructorInvocation
              superKeyword: super @78
              argumentList: ArgumentList
                leftParenthesis: ( @83
                arguments2
                  IntegerLiteral
                    literal: 0 @84
                    staticType: int
                  UnqualifiedNameExpression
                    name: _notSerializableExpression @-1
                    resolution: <null>
                    staticType: null
                arguments(v1)
                  IntegerLiteral
                    literal: 0 @84
                    staticType: int
                  SimpleIdentifier
                    token: _notSerializableExpression @-1
                    element: <null>
                    staticType: null
                rightParenthesis: ) @94
              element: <testLibrary>::@class::A::@constructor::new
          superConstructor: <testLibrary>::@class::A::@constructor::new
''');
  }

  test_const_invalid_functionExpression_superConstructorInvocation_nextArgument() async {
    var library = await buildLibrary(r'''
class A {
  const A(Object? a, Object? b);
}

class B extends A {
  const B() : super(() {}, 1);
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
            #F2 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:18)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 18
              formalParameters
                #F3 requiredPositional isOriginDeclaration a (nameOffset:28) (firstTokenOffset:20) (offset:28)
                  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::a
                #F4 requiredPositional isOriginDeclaration b (nameOffset:39) (firstTokenOffset:31) (offset:39)
                  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::b
        #F5 hasExtendsClause class B (nameOffset:52) (firstTokenOffset:46) (offset:52)
          element: <testLibrary>::@class::B
          constructors
            #F6 isComplete isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:68) (offset:74)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
              typeNameOffset: 74
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
          formalParameters
            #E0 requiredPositional a
              firstFragment: #F3
              type: Object?
            #E1 requiredPositional b
              firstFragment: #F4
              type: Object?
    isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F5
      supertype: A
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F6
          constantInitializers
            SuperConstructorInvocation
              superKeyword: super @80
              argumentList: ArgumentList
                leftParenthesis: ( @85
                arguments2
                  UnqualifiedNameExpression
                    name: _notSerializableExpression @-1
                    resolution: <null>
                    staticType: null
                  IntegerLiteral
                    literal: 1 @93
                    staticType: int
                arguments(v1)
                  SimpleIdentifier
                    token: _notSerializableExpression @-1
                    element: <null>
                    staticType: null
                  IntegerLiteral
                    literal: 1 @93
                    staticType: int
                rightParenthesis: ) @94
              element: <testLibrary>::@class::A::@constructor::new
          superConstructor: <testLibrary>::@class::A::@constructor::new
''');
  }

  @FailingTest(issue: 'https://github.com/dart-lang/sdk/issues/44522')
  test_const_invalid_intLiteral() async {
    var library = await buildLibrary(r'''
const int x = 0x;
''');
    checkElementText(library, r'''
const int x = 0;
''');
  }

  test_const_invalid_methodInvocation() async {
    var library = await buildLibrary(r'''
const a = 'abc'.codeUnitAt(0);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            ReceiverMethodInvocation
              receiver: SimpleStringLiteral
                literal: 'abc' @10
              operator: . @15
              name: codeUnitAt @16
              argumentList: ArgumentList
                leftParenthesis: ( @26
                arguments2
                  IntegerLiteral
                    literal: 0 @27
                    staticType: int
                rightParenthesis: ) @28
              resolution: ExecutableInvocationResolution
                element: dart:core::@class::String::@method::codeUnitAt
                invokeType: int Function(int)
                type: int
              staticType: int
          constantInitializer: expression_1
            MethodInvocation
              target: SimpleStringLiteral
                literal: 'abc' @10
              operator: . @15
              methodName: SimpleIdentifier
                token: codeUnitAt @16
                element: dart:core::@class::String::@method::codeUnitAt
                staticType: int Function(int)
              argumentList: ArgumentList
                leftParenthesis: ( @26
                arguments
                  IntegerLiteral
                    literal: 0 @27
                    staticType: int
                rightParenthesis: ) @28
              staticInvokeType: int Function(int)
              staticType: int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_invalid_methodInvocation_functionTypeCall() async {
    var library = await buildLibrary(r'''
void f<T extends num>(T _) {}
const a = f;
const b = a.call<int>(0);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:36) (firstTokenOffset:36) (offset:36)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            UnqualifiedNameExpression
              name: f @40
              resolution: ExecutableTearOffResolution
                element: <testLibrary>::@function::f
                type: void Function<T extends num>(T)
              staticType: void Function<T extends num>(T)
          constantInitializer: expression_1
            SimpleIdentifier
              token: f @40
              element: <testLibrary>::@function::f
              staticType: void Function<T extends num>(T)
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:49) (firstTokenOffset:49) (offset:49)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_2
            ReceiverMethodInvocation
              receiver: UnqualifiedNameExpression
                name: a @53
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@getter::a
                  type: void Function<T extends num>(T)
                staticType: void Function<T extends num>(T)
              operator: . @54
              name: call @55
              typeArguments: TypeArgumentList
                leftBracket: < @59
                arguments
                  NamedType
                    name: int @60
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @63
              argumentList: ArgumentList
                leftParenthesis: ( @64
                arguments2
                  IntegerLiteral
                    literal: 0 @65
                    staticType: int
                rightParenthesis: ) @66
              resolution: FunctionCallInvocationResolution
                functionType: void Function<T extends num>(T)
                invokeType: void Function(int)
                type: void
              staticType: void
              typeArgumentTypes
                int
          constantInitializer: expression_3
            MethodInvocation
              target: SimpleIdentifier
                token: a @53
                element: <testLibrary>::@getter::a
                staticType: void Function<T extends num>(T)
              operator: . @54
              methodName: SimpleIdentifier
                token: call @55
                element: <null>
                staticType: void Function(int)
              typeArguments: TypeArgumentList
                leftBracket: < @59
                arguments
                  NamedType
                    name: int @60
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @63
              argumentList: ArgumentList
                leftParenthesis: ( @64
                arguments
                  IntegerLiteral
                    literal: 0 @65
                    staticType: int
                rightParenthesis: ) @66
              staticInvokeType: void Function(int)
              staticType: void
              typeArgumentTypes
                int
          inducedGetter: #F4
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:36)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:49)
          element: <testLibrary>::@getter::b
          inducingVariable: #F3
      functions
        #F5 isComplete isOriginDeclaration isStatic f (nameOffset:5) (firstTokenOffset:0) (offset:5)
          element: <testLibrary>::@function::f
          typeParameters
            #F6 T (nameOffset:7) (firstTokenOffset:7) (offset:7)
              element: #E0 T
          formalParameters
            #F7 requiredPositional isOriginDeclaration _ (nameOffset:24) (firstTokenOffset:22) (offset:24)
              element: <testLibrary>::@function::f::@formalParameter::_
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: void Function<T extends num>(T)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::a
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F3
      type: void
      constantInitializer2: expression_2
      constantInitializer: expression_3
      getter: <testLibrary>::@getter::b
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: void Function<T extends num>(T)
      variable: <testLibrary>::@topLevelVariable::a
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F4
      returnType: void
      variable: <testLibrary>::@topLevelVariable::b
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F5
      typeParameters
        #E0 T
          firstFragment: #F6
          bound: num
      formalParameters
        #E1 requiredPositional _
          firstFragment: #F7
          type: T
      returnType: void
''');
  }

  test_const_invalid_patternAssignment() async {
    var library = await buildLibrary(r'''
const v = (a,) = (0,);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            UnqualifiedNameExpression
              name: _notSerializableExpression @-1
              resolution: <null>
              staticType: null
          constantInitializer: expression_1
            SimpleIdentifier
              token: _notSerializableExpression @-1
              element: <null>
              staticType: null
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::v
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F1
      type: (int,)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F2
      returnType: (int,)
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_invalid_topLevel() async {
    var library = await buildLibrary(r'''
const v = 1 + foo();
int foo() => 42;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            BinaryOperatorInvocation
              leftOperand: IntegerLiteral
                literal: 1 @10
                staticType: int
              operator: + @12
              rightOperand: UnqualifiedFunctionInvocation
                name: foo @14
                argumentList: ArgumentList
                  leftParenthesis: ( @17
                  rightParenthesis: ) @18
                resolution: ExecutableInvocationResolution
                  element: <testLibrary>::@function::foo
                  invokeType: int Function()
                  type: int
                staticType: int
              binaryOperator: add
              element: dart:core::@class::num::@method::+
              staticType: int
          constantInitializer: expression_1
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @10
                staticType: int
              operator: + @12
              rightOperand: MethodInvocation
                methodName: SimpleIdentifier
                  token: foo @14
                  element: <testLibrary>::@function::foo
                  staticType: int Function()
                argumentList: ArgumentList
                  leftParenthesis: ( @17
                  rightParenthesis: ) @18
                staticInvokeType: int Function()
                staticType: int
              element: dart:core::@class::num::@method::+
              staticInvokeType: num Function(num)
              staticType: int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::v
          inducingVariable: #F1
      functions
        #F3 isComplete isOriginDeclaration isStatic foo (nameOffset:25) (firstTokenOffset:21) (offset:25)
          element: <testLibrary>::@function::foo
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::v
  functions
    isOriginDeclaration isStatic foo
      reference: <testLibrary>::@function::foo
      firstFragment: #F3
      returnType: int
''');
  }

  test_const_invalid_topLevel_switchExpression() async {
    var library = await buildLibrary(r'''
const a =
    0 +
    switch (true) {
      _ => 1,
    };
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            UnqualifiedNameExpression
              name: _notSerializableExpression @-1
              resolution: <null>
              staticType: null
          constantInitializer: expression_1
            SimpleIdentifier
              token: _notSerializableExpression @-1
              element: <null>
              staticType: null
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_invalid_typeMismatch() async {
    var library = await buildLibrary(r'''
const int a = 0;
const bool b = a + 5;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:10) (firstTokenOffset:10) (offset:10)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            IntegerLiteral
              literal: 0 @14
              staticType: int
          inducedGetter: #F2
        #F3 hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:28) (firstTokenOffset:28) (offset:28)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_1
            BinaryOperatorInvocation
              leftOperand: UnqualifiedNameExpression
                name: a @32
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@getter::a
                  type: int
                staticType: int
              operator: + @34
              rightOperand: IntegerLiteral
                literal: 5 @36
                staticType: int
              binaryOperator: add
              element: dart:core::@class::num::@method::+
              staticType: int
          constantInitializer: expression_2
            BinaryExpression
              leftOperand: SimpleIdentifier
                token: a @32
                element: <testLibrary>::@getter::a
                staticType: int
              operator: + @34
              rightOperand: IntegerLiteral
                literal: 5 @36
                staticType: int
              element: dart:core::@class::num::@method::+
              staticInvokeType: num Function(num)
              staticType: int
          inducedGetter: #F4
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:28)
          element: <testLibrary>::@getter::b
          inducingVariable: #F3
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
    hasInitializer isConst isOriginDeclaration isStatic b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F3
      type: bool
      constantInitializer2: expression_1
      constantInitializer: expression_2
      getter: <testLibrary>::@getter::b
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::a
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F4
      returnType: bool
      variable: <testLibrary>::@topLevelVariable::b
''');
  }

  test_const_invokeConstructor_argument_receiverPropertyExtraction() async {
    var library = await buildLibrary(r'''
class A {
  const A(int value);
  static const zero = 0;
}

const v = A(A.zero);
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
          fields
            #F2 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic zero (nameOffset:47) (firstTokenOffset:47) (offset:47)
              element: <testLibrary>::@class::A::@field::zero
              constantInitializer2: expression_0
                IntegerLiteral
                  literal: 0 @54
                  staticType: int
              inducedGetter: #F3
          constructors
            #F4 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:18)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 18
              formalParameters
                #F5 requiredPositional isOriginDeclaration value (nameOffset:24) (firstTokenOffset:20) (offset:24)
                  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::value
          getters
            #F3 isComplete isOriginVariable isStatic zero (nameOffset:<null>) (firstTokenOffset:<null>) (offset:47)
              element: <testLibrary>::@class::A::@getter::zero
              inducingVariable: #F2
      topLevelVariables
        #F6 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:66) (firstTokenOffset:66) (offset:66)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_1
            TypeQualifiedConstructorInvocation
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: A @70
                  element: <testLibrary>::@class::A
                  type: A
                element: <testLibrary>::@class::A::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: ( @71
                arguments2
                  ReceiverPropertyExtraction
                    receiver: StaticQualifier
                      name: A @72
                      element: <testLibrary>::@class::A
                    operator: . @73
                    name: zero @74
                    resolution: GetterInvocationResolution
                      element: <testLibrary>::@class::A::@getter::zero
                      type: int
                    staticType: int
                rightParenthesis: ) @78
              staticType: A
          constantInitializer: expression_2
            InstanceCreationExpression
              constructorName: ConstructorName
                type: NamedType
                  name: A @70
                  element: <testLibrary>::@class::A
                  type: A
                element: <testLibrary>::@class::A::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: ( @71
                arguments
                  PrefixedIdentifier
                    prefix: SimpleIdentifier
                      token: A @72
                      element: <testLibrary>::@class::A
                      staticType: null
                    period: . @73
                    identifier: SimpleIdentifier
                      token: zero @74
                      element: <testLibrary>::@class::A::@getter::zero
                      staticType: int
                    element: <testLibrary>::@class::A::@getter::zero
                    staticType: int
                rightParenthesis: ) @78
              staticType: A
          inducedGetter: #F7
      getters
        #F7 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:66)
          element: <testLibrary>::@getter::v
          inducingVariable: #F6
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      fields
        hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer zero
          reference: <testLibrary>::@class::A::@field::zero
          firstFragment: #F2
          type: int
          constantInitializer2: expression_0
          getter: <testLibrary>::@class::A::@getter::zero
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F4
          formalParameters
            #E0 requiredPositional value
              firstFragment: #F5
              type: int
      getters
        isOriginVariable isStatic zero
          reference: <testLibrary>::@class::A::@getter::zero
          firstFragment: #F3
          returnType: int
          variable: <testLibrary>::@class::A::@field::zero
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F6
      type: A
      constantInitializer2: expression_1
      constantInitializer: expression_2
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F7
      returnType: A
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_invokeConstructor_argument_receiverPropertyExtraction_contextualKeyword() async {
    var library = await buildLibrary(r'''
class A {
  const A(int value);
  static const when = 0;
}

const v = A(A.when);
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
          fields
            #F2 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic when (nameOffset:47) (firstTokenOffset:47) (offset:47)
              element: <testLibrary>::@class::A::@field::when
              constantInitializer2: expression_0
                IntegerLiteral
                  literal: 0 @54
                  staticType: int
              inducedGetter: #F3
          constructors
            #F4 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:18)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 18
              formalParameters
                #F5 requiredPositional isOriginDeclaration value (nameOffset:24) (firstTokenOffset:20) (offset:24)
                  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::value
          getters
            #F3 isComplete isOriginVariable isStatic when (nameOffset:<null>) (firstTokenOffset:<null>) (offset:47)
              element: <testLibrary>::@class::A::@getter::when
              inducingVariable: #F2
      topLevelVariables
        #F6 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:66) (firstTokenOffset:66) (offset:66)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_1
            TypeQualifiedConstructorInvocation
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: A @70
                  element: <testLibrary>::@class::A
                  type: A
                element: <testLibrary>::@class::A::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: ( @71
                arguments2
                  ReceiverPropertyExtraction
                    receiver: StaticQualifier
                      name: A @72
                      element: <testLibrary>::@class::A
                    operator: . @73
                    name: when @74
                    resolution: GetterInvocationResolution
                      element: <testLibrary>::@class::A::@getter::when
                      type: int
                    staticType: int
                rightParenthesis: ) @78
              staticType: A
          constantInitializer: expression_2
            InstanceCreationExpression
              constructorName: ConstructorName
                type: NamedType
                  name: A @70
                  element: <testLibrary>::@class::A
                  type: A
                element: <testLibrary>::@class::A::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: ( @71
                arguments
                  PrefixedIdentifier
                    prefix: SimpleIdentifier
                      token: A @72
                      element: <testLibrary>::@class::A
                      staticType: null
                    period: . @73
                    identifier: SimpleIdentifier
                      token: when @74
                      element: <testLibrary>::@class::A::@getter::when
                      staticType: int
                    element: <testLibrary>::@class::A::@getter::when
                    staticType: int
                rightParenthesis: ) @78
              staticType: A
          inducedGetter: #F7
      getters
        #F7 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:66)
          element: <testLibrary>::@getter::v
          inducingVariable: #F6
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      fields
        hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer when
          reference: <testLibrary>::@class::A::@field::when
          firstFragment: #F2
          type: int
          constantInitializer2: expression_0
          getter: <testLibrary>::@class::A::@getter::when
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F4
          formalParameters
            #E0 requiredPositional value
              firstFragment: #F5
              type: int
      getters
        isOriginVariable isStatic when
          reference: <testLibrary>::@class::A::@getter::when
          firstFragment: #F3
          returnType: int
          variable: <testLibrary>::@class::A::@field::when
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F6
      type: A
      constantInitializer2: expression_1
      constantInitializer: expression_2
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F7
      returnType: A
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_invokeConstructor_argument_receiverPropertyExtraction_reservedWord() async {
    var library = await buildLibrary(r'''
class A {
  const A(int value);
}

const v = A(A.class);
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
            #F2 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:18)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 18
              formalParameters
                #F3 requiredPositional isOriginDeclaration value (nameOffset:24) (firstTokenOffset:20) (offset:24)
                  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::value
      topLevelVariables
        #F4 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:41) (firstTokenOffset:41) (offset:41)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: A @45
                  element: <testLibrary>::@class::A
                  type: A
                element: <testLibrary>::@class::A::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: ( @46
                arguments2
                  ReceiverPropertyExtraction
                    receiver: StaticQualifier
                      name: A @47
                      element: <testLibrary>::@class::A
                    operator: . @48
                    name: class @49
                    resolution: InvalidNamedReadResolution
                      recoveryElement: <null>
                    staticType: InvalidType
                rightParenthesis: ) @54
              staticType: A
          constantInitializer: expression_1
            InstanceCreationExpression
              constructorName: ConstructorName
                type: NamedType
                  name: A @45
                  element: <testLibrary>::@class::A
                  type: A
                element: <testLibrary>::@class::A::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: ( @46
                arguments
                  PrefixedIdentifier
                    prefix: SimpleIdentifier
                      token: A @47
                      element: <testLibrary>::@class::A
                      staticType: null
                    period: . @48
                    identifier: SimpleIdentifier
                      token: class @49
                      element: <null>
                      staticType: InvalidType
                    element: <null>
                    staticType: InvalidType
                rightParenthesis: ) @54
              staticType: A
          inducedGetter: #F5
      getters
        #F5 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:41)
          element: <testLibrary>::@getter::v
          inducingVariable: #F4
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
          formalParameters
            #E0 requiredPositional value
              firstFragment: #F3
              type: int
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F4
      type: A
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F5
      returnType: A
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_invokeConstructor_extension_generic() async {
    var library = await buildLibrary(r'''
class A<U> {
  const A(Object? o);
}

extension E<T> on A<List<T>> {
  const factory named(T t) = A<List<T>>;
}

const x = E.named(0);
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
            #F2 U (nameOffset:8) (firstTokenOffset:8) (offset:8)
              element: #E0 U
          constructors
            #F3 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:15) (offset:21)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 21
              formalParameters
                #F4 requiredPositional isOriginDeclaration o (nameOffset:31) (firstTokenOffset:23) (offset:31)
                  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::o
      extensions
        #F5 extension E (nameOffset:48) (firstTokenOffset:38) (offset:48)
          element: <testLibrary>::@extension::E
          typeParameters
            #F6 T (nameOffset:50) (firstTokenOffset:50) (offset:50)
              element: #E1 T
          constructors
            #F7 isComplete isConst isFactory isOriginDeclaration isRedirecting named (nameOffset:85) (firstTokenOffset:71) (offset:85)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 77
              typeName: null
              formalParameters
                #F8 requiredPositional isOriginDeclaration t (nameOffset:93) (firstTokenOffset:91) (offset:93)
                  element: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
      topLevelVariables
        #F9 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:119) (firstTokenOffset:119) (offset:119)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: E @123
                  element: <testLibrary>::@extension::E
                  type: A<List<int>>
                selector: ConstructorSelector
                  period: . @124
                  name2: named @125
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@extension::E::@constructor::named
                  substitution: {T: int}
              argumentList: ArgumentList
                leftParenthesis: ( @130
                arguments2
                  IntegerLiteral
                    literal: 0 @131
                    staticType: int
                rightParenthesis: ) @132
              staticType: A<List<int>>
          constantInitializer: expression_1
            InstanceCreationExpression
              constructorName: ConstructorName
                type: NamedType
                  name: E @123
                  element: <testLibrary>::@extension::E
                  type: A<List<int>>
                period: . @124
                name: SimpleIdentifier
                  token: named @125
                  element: SubstitutedConstructorElementImpl
                    baseElement: <testLibrary>::@extension::E::@constructor::named
                    substitution: {T: int}
                  staticType: null
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@extension::E::@constructor::named
                  substitution: {T: int}
              argumentList: ArgumentList
                leftParenthesis: ( @130
                arguments
                  IntegerLiteral
                    literal: 0 @131
                    staticType: int
                rightParenthesis: ) @132
              staticType: A<List<int>>
          inducedGetter: #F10
      getters
        #F10 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:119)
          element: <testLibrary>::@getter::x
          inducingVariable: #F9
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 U
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
          formalParameters
            #E2 requiredPositional o
              firstFragment: #F4
              type: Object?
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F5
      typeParameters
        #E1 T
          firstFragment: #F6
      extendedType: A<List<T>>
      onDeclaration: <testLibrary>::@class::A
      constructors
        hasEnclosingTypeParameterReference isConst isFactory isOriginDeclaration isRedirecting named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F7
          formalParameters
            #E3 requiredPositional t
              firstFragment: #F8
              type: T
          returnType: A<List<T>>
          redirectedConstructor: SubstitutedConstructorElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::new
            substitution: {U: List<T>}
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F9
      type: A<List<int>>
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F10
      returnType: A<List<int>>
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_invokeConstructor_extension_notGeneric() async {
    var library = await buildLibrary(r'''
class A {
  const A();
}

extension E on A {
  const factory named() = A;
}

const x = E.named();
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
            #F2 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:18)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 18
      extensions
        #F3 extension E (nameOffset:36) (firstTokenOffset:26) (offset:36)
          element: <testLibrary>::@extension::E
          constructors
            #F4 isComplete isConst isFactory isOriginDeclaration isRedirecting named (nameOffset:61) (firstTokenOffset:47) (offset:61)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 53
              typeName: null
      topLevelVariables
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:83) (firstTokenOffset:83) (offset:83)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: E @87
                  element: <testLibrary>::@extension::E
                  type: A
                selector: ConstructorSelector
                  period: . @88
                  name2: named @89
                element: <testLibrary>::@extension::E::@constructor::named
              argumentList: ArgumentList
                leftParenthesis: ( @94
                rightParenthesis: ) @95
              staticType: A
          constantInitializer: expression_1
            InstanceCreationExpression
              constructorName: ConstructorName
                type: NamedType
                  name: E @87
                  element: <testLibrary>::@extension::E
                  type: A
                period: . @88
                name: SimpleIdentifier
                  token: named @89
                  element: <testLibrary>::@extension::E::@constructor::named
                  staticType: null
                element: <testLibrary>::@extension::E::@constructor::named
              argumentList: ArgumentList
                leftParenthesis: ( @94
                rightParenthesis: ) @95
              staticType: A
          inducedGetter: #F6
      getters
        #F6 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:83)
          element: <testLibrary>::@getter::x
          inducingVariable: #F5
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isConst isOriginDeclaration new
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
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F5
      type: A
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F6
      returnType: A
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_invokeConstructor_generic_named() async {
    var library = await buildLibrary(r'''
class C<K, V> {
  const C.named(K k, V v);
}

const V = const C<int, String>.named(1, '222');
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          typeParameters
            #F2 K (nameOffset:8) (firstTokenOffset:8) (offset:8)
              element: #E0 K
            #F3 V (nameOffset:11) (firstTokenOffset:11) (offset:11)
              element: #E1 V
          constructors
            #F4 isConst isOriginDeclaration named (nameOffset:26) (firstTokenOffset:18) (offset:26)
              element: <testLibrary>::@class::C::@constructor::named
              typeName: C
              typeNameOffset: 24
              periodOffset: 25
              formalParameters
                #F5 requiredPositional isOriginDeclaration k (nameOffset:34) (firstTokenOffset:32) (offset:34)
                  element: <testLibrary>::@class::C::@constructor::named::@formalParameter::k
                #F6 requiredPositional isOriginDeclaration v (nameOffset:39) (firstTokenOffset:37) (offset:39)
                  element: <testLibrary>::@class::C::@constructor::named::@formalParameter::v
      topLevelVariables
        #F7 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:52) (firstTokenOffset:52) (offset:52)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @56
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: C @62
                  typeArguments: TypeArgumentList
                    leftBracket: < @63
                    arguments
                      NamedType
                        name: int @64
                        element: dart:core::@class::int
                        type: int
                      NamedType
                        name: String @69
                        element: dart:core::@class::String
                        type: String
                    rightBracket: > @75
                  element: <testLibrary>::@class::C
                  type: C<int, String>
                selector: ConstructorSelector
                  period: . @76
                  name2: named @77
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::C::@constructor::named
                  substitution: {K: int, V: String}
              argumentList: ArgumentList
                leftParenthesis: ( @82
                arguments2
                  IntegerLiteral
                    literal: 1 @83
                    staticType: int
                  SimpleStringLiteral
                    literal: '222' @86
                rightParenthesis: ) @91
              staticType: C<int, String>
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @56
              constructorName: ConstructorName
                type: NamedType
                  name: C @62
                  typeArguments: TypeArgumentList
                    leftBracket: < @63
                    arguments
                      NamedType
                        name: int @64
                        element: dart:core::@class::int
                        type: int
                      NamedType
                        name: String @69
                        element: dart:core::@class::String
                        type: String
                    rightBracket: > @75
                  element: <testLibrary>::@class::C
                  type: C<int, String>
                period: . @76
                name: SimpleIdentifier
                  token: named @77
                  element: SubstitutedConstructorElementImpl
                    baseElement: <testLibrary>::@class::C::@constructor::named
                    substitution: {K: int, V: String}
                  staticType: null
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::C::@constructor::named
                  substitution: {K: int, V: String}
              argumentList: ArgumentList
                leftParenthesis: ( @82
                arguments
                  IntegerLiteral
                    literal: 1 @83
                    staticType: int
                  SimpleStringLiteral
                    literal: '222' @86
                rightParenthesis: ) @91
              staticType: C<int, String>
          inducedGetter: #F8
      getters
        #F8 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:52)
          element: <testLibrary>::@getter::V
          inducingVariable: #F7
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      typeParameters
        #E0 K
          firstFragment: #F2
        #E1 V
          firstFragment: #F3
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration named
          reference: <testLibrary>::@class::C::@constructor::named
          firstFragment: #F4
          formalParameters
            #E2 requiredPositional k
              firstFragment: #F5
              type: K
            #E3 requiredPositional v
              firstFragment: #F6
              type: V
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F7
      type: C<int, String>
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F8
      returnType: C<int, String>
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_generic_named_imported() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C<K, V> {
  const C.named(K k, V v);
}
''');
    var library = await buildLibrary(r'''
import 'a.dart';

const V = const C<int, String>.named(1, '222');
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:24) (firstTokenOffset:24) (offset:24)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @28
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: C @34
                  typeArguments: TypeArgumentList
                    leftBracket: < @35
                    arguments
                      NamedType
                        name: int @36
                        element: dart:core::@class::int
                        type: int
                      NamedType
                        name: String @41
                        element: dart:core::@class::String
                        type: String
                    rightBracket: > @47
                  element: package:test/a.dart::@class::C
                  type: C<int, String>
                selector: ConstructorSelector
                  period: . @48
                  name2: named @49
                element: SubstitutedConstructorElementImpl
                  baseElement: package:test/a.dart::@class::C::@constructor::named
                  substitution: {K: int, V: String}
              argumentList: ArgumentList
                leftParenthesis: ( @54
                arguments2
                  IntegerLiteral
                    literal: 1 @55
                    staticType: int
                  SimpleStringLiteral
                    literal: '222' @58
                rightParenthesis: ) @63
              staticType: C<int, String>
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @28
              constructorName: ConstructorName
                type: NamedType
                  name: C @34
                  typeArguments: TypeArgumentList
                    leftBracket: < @35
                    arguments
                      NamedType
                        name: int @36
                        element: dart:core::@class::int
                        type: int
                      NamedType
                        name: String @41
                        element: dart:core::@class::String
                        type: String
                    rightBracket: > @47
                  element: package:test/a.dart::@class::C
                  type: C<int, String>
                period: . @48
                name: SimpleIdentifier
                  token: named @49
                  element: SubstitutedConstructorElementImpl
                    baseElement: package:test/a.dart::@class::C::@constructor::named
                    substitution: {K: int, V: String}
                  staticType: null
                element: SubstitutedConstructorElementImpl
                  baseElement: package:test/a.dart::@class::C::@constructor::named
                  substitution: {K: int, V: String}
              argumentList: ArgumentList
                leftParenthesis: ( @54
                arguments
                  IntegerLiteral
                    literal: 1 @55
                    staticType: int
                  SimpleStringLiteral
                    literal: '222' @58
                rightParenthesis: ) @63
              staticType: C<int, String>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:24)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: C<int, String>
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: C<int, String>
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_generic_named_imported_withPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C<K, V> {
  const C.named(K k, V v);
}
''');
    var library = await buildLibrary(r'''
import 'a.dart' as p;

const V = const p.C<int, String>.named(1, '222');
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart as p (nameOffset:19) (firstTokenOffset:<null>) (offset:19)
      prefixes
        <testLibraryFragment>::@prefix::p
          fragments: @19
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:29) (firstTokenOffset:29) (offset:29)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @33
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  importPrefix: ImportPrefixReference
                    name: p @39
                    period: . @40
                    element: <testLibraryFragment>::@prefix::p
                  name: C @41
                  typeArguments: TypeArgumentList
                    leftBracket: < @42
                    arguments
                      NamedType
                        name: int @43
                        element: dart:core::@class::int
                        type: int
                      NamedType
                        name: String @48
                        element: dart:core::@class::String
                        type: String
                    rightBracket: > @54
                  element: package:test/a.dart::@class::C
                  type: C<int, String>
                selector: ConstructorSelector
                  period: . @55
                  name2: named @56
                element: SubstitutedConstructorElementImpl
                  baseElement: package:test/a.dart::@class::C::@constructor::named
                  substitution: {K: int, V: String}
              argumentList: ArgumentList
                leftParenthesis: ( @61
                arguments2
                  IntegerLiteral
                    literal: 1 @62
                    staticType: int
                  SimpleStringLiteral
                    literal: '222' @65
                rightParenthesis: ) @70
              staticType: C<int, String>
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @33
              constructorName: ConstructorName
                type: NamedType
                  importPrefix: ImportPrefixReference
                    name: p @39
                    period: . @40
                    element: <testLibraryFragment>::@prefix::p
                  name: C @41
                  typeArguments: TypeArgumentList
                    leftBracket: < @42
                    arguments
                      NamedType
                        name: int @43
                        element: dart:core::@class::int
                        type: int
                      NamedType
                        name: String @48
                        element: dart:core::@class::String
                        type: String
                    rightBracket: > @54
                  element: package:test/a.dart::@class::C
                  type: C<int, String>
                period: . @55
                name: SimpleIdentifier
                  token: named @56
                  element: SubstitutedConstructorElementImpl
                    baseElement: package:test/a.dart::@class::C::@constructor::named
                    substitution: {K: int, V: String}
                  staticType: null
                element: SubstitutedConstructorElementImpl
                  baseElement: package:test/a.dart::@class::C::@constructor::named
                  substitution: {K: int, V: String}
              argumentList: ArgumentList
                leftParenthesis: ( @61
                arguments
                  IntegerLiteral
                    literal: 1 @62
                    staticType: int
                  SimpleStringLiteral
                    literal: '222' @65
                rightParenthesis: ) @70
              staticType: C<int, String>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: C<int, String>
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: C<int, String>
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_generic_noTypeArguments() async {
    var library = await buildLibrary(r'''
class C<K, V> {
  const C();
}

const V = const C();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          typeParameters
            #F2 K (nameOffset:8) (firstTokenOffset:8) (offset:8)
              element: #E0 K
            #F3 V (nameOffset:11) (firstTokenOffset:11) (offset:11)
              element: #E1 V
          constructors
            #F4 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:18) (offset:24)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
              typeNameOffset: 24
      topLevelVariables
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:38) (firstTokenOffset:38) (offset:38)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @42
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: C @48
                  element: <testLibrary>::@class::C
                  type: C<dynamic, dynamic>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::C::@constructor::new
                  substitution: {K: dynamic, V: dynamic}
              argumentList: ArgumentList
                leftParenthesis: ( @49
                rightParenthesis: ) @50
              staticType: C<dynamic, dynamic>
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @42
              constructorName: ConstructorName
                type: NamedType
                  name: C @48
                  element: <testLibrary>::@class::C
                  type: C<dynamic, dynamic>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::C::@constructor::new
                  substitution: {K: dynamic, V: dynamic}
              argumentList: ArgumentList
                leftParenthesis: ( @49
                rightParenthesis: ) @50
              staticType: C<dynamic, dynamic>
          inducedGetter: #F6
      getters
        #F6 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:38)
          element: <testLibrary>::@getter::V
          inducingVariable: #F5
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      typeParameters
        #E0 K
          firstFragment: #F2
        #E1 V
          firstFragment: #F3
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F4
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F5
      type: C<dynamic, dynamic>
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F6
      returnType: C<dynamic, dynamic>
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_generic_noTypeArguments_inferred() async {
    var library = await buildLibrary(r'''
class A<T> {
  final T t;
  const A(this.t);
}

const Object a = const A(0);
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
          fields
            #F3 isFinal isOriginDeclaration t (nameOffset:23) (firstTokenOffset:23) (offset:23)
              element: <testLibrary>::@class::A::@field::t
              inducedGetter: #F4
          constructors
            #F5 isComplete isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:28) (offset:34)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 34
              formalParameters
                #F6 requiredPositional hasImplicitType isFinal isOriginDeclaration this.t (nameOffset:41) (firstTokenOffset:36) (offset:41)
                  element: <testLibrary>::@class::A::@constructor::new::@formalParameter::t
          getters
            #F4 isComplete isOriginVariable t (nameOffset:<null>) (firstTokenOffset:<null>) (offset:23)
              element: <testLibrary>::@class::A::@getter::t
              inducingVariable: #F3
      topLevelVariables
        #F7 hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:61) (firstTokenOffset:61) (offset:61)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @65
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: A @71
                  element: <testLibrary>::@class::A
                  type: A<int>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::A::@constructor::new
                  substitution: {T: int}
              argumentList: ArgumentList
                leftParenthesis: ( @72
                arguments2
                  IntegerLiteral
                    literal: 0 @73
                    staticType: int
                rightParenthesis: ) @74
              staticType: A<int>
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @65
              constructorName: ConstructorName
                type: NamedType
                  name: A @71
                  element: <testLibrary>::@class::A
                  type: A<int>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::A::@constructor::new
                  substitution: {T: int}
              argumentList: ArgumentList
                leftParenthesis: ( @72
                arguments
                  IntegerLiteral
                    literal: 0 @73
                    staticType: int
                rightParenthesis: ) @74
              staticType: A<int>
          inducedGetter: #F8
      getters
        #F8 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:61)
          element: <testLibrary>::@getter::a
          inducingVariable: #F7
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      fields
        hasEnclosingTypeParameterReference isFinal isOriginDeclaration t
          reference: <testLibrary>::@class::A::@field::t
          firstFragment: #F3
          type: T
          getter: <testLibrary>::@class::A::@getter::t
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F5
          formalParameters
            #E1 requiredPositional hasImplicitType isFinal this.t
              firstFragment: #F6
              type: T
              field: <testLibrary>::@class::A::@field::t
      getters
        hasEnclosingTypeParameterReference isOriginVariable t
          reference: <testLibrary>::@class::A::@getter::t
          firstFragment: #F4
          returnType: T
          variable: <testLibrary>::@class::A::@field::t
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F7
      type: Object
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F8
      returnType: Object
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_invokeConstructor_generic_unnamed() async {
    var library = await buildLibrary(r'''
class C<K, V> {
  const C();
}

const V = const C<int, String>();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          typeParameters
            #F2 K (nameOffset:8) (firstTokenOffset:8) (offset:8)
              element: #E0 K
            #F3 V (nameOffset:11) (firstTokenOffset:11) (offset:11)
              element: #E1 V
          constructors
            #F4 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:18) (offset:24)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
              typeNameOffset: 24
      topLevelVariables
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:38) (firstTokenOffset:38) (offset:38)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @42
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: C @48
                  typeArguments: TypeArgumentList
                    leftBracket: < @49
                    arguments
                      NamedType
                        name: int @50
                        element: dart:core::@class::int
                        type: int
                      NamedType
                        name: String @55
                        element: dart:core::@class::String
                        type: String
                    rightBracket: > @61
                  element: <testLibrary>::@class::C
                  type: C<int, String>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::C::@constructor::new
                  substitution: {K: int, V: String}
              argumentList: ArgumentList
                leftParenthesis: ( @62
                rightParenthesis: ) @63
              staticType: C<int, String>
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @42
              constructorName: ConstructorName
                type: NamedType
                  name: C @48
                  typeArguments: TypeArgumentList
                    leftBracket: < @49
                    arguments
                      NamedType
                        name: int @50
                        element: dart:core::@class::int
                        type: int
                      NamedType
                        name: String @55
                        element: dart:core::@class::String
                        type: String
                    rightBracket: > @61
                  element: <testLibrary>::@class::C
                  type: C<int, String>
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@class::C::@constructor::new
                  substitution: {K: int, V: String}
              argumentList: ArgumentList
                leftParenthesis: ( @62
                rightParenthesis: ) @63
              staticType: C<int, String>
          inducedGetter: #F6
      getters
        #F6 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:38)
          element: <testLibrary>::@getter::V
          inducingVariable: #F5
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      typeParameters
        #E0 K
          firstFragment: #F2
        #E1 V
          firstFragment: #F3
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F4
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F5
      type: C<int, String>
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F6
      returnType: C<int, String>
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_generic_unnamed_imported() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C<K, V> {
  const C();
}
''');
    var library = await buildLibrary(r'''
import 'a.dart';

const V = const C<int, String>();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:24) (firstTokenOffset:24) (offset:24)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @28
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: C @34
                  typeArguments: TypeArgumentList
                    leftBracket: < @35
                    arguments
                      NamedType
                        name: int @36
                        element: dart:core::@class::int
                        type: int
                      NamedType
                        name: String @41
                        element: dart:core::@class::String
                        type: String
                    rightBracket: > @47
                  element: package:test/a.dart::@class::C
                  type: C<int, String>
                element: SubstitutedConstructorElementImpl
                  baseElement: package:test/a.dart::@class::C::@constructor::new
                  substitution: {K: int, V: String}
              argumentList: ArgumentList
                leftParenthesis: ( @48
                rightParenthesis: ) @49
              staticType: C<int, String>
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @28
              constructorName: ConstructorName
                type: NamedType
                  name: C @34
                  typeArguments: TypeArgumentList
                    leftBracket: < @35
                    arguments
                      NamedType
                        name: int @36
                        element: dart:core::@class::int
                        type: int
                      NamedType
                        name: String @41
                        element: dart:core::@class::String
                        type: String
                    rightBracket: > @47
                  element: package:test/a.dart::@class::C
                  type: C<int, String>
                element: SubstitutedConstructorElementImpl
                  baseElement: package:test/a.dart::@class::C::@constructor::new
                  substitution: {K: int, V: String}
              argumentList: ArgumentList
                leftParenthesis: ( @48
                rightParenthesis: ) @49
              staticType: C<int, String>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:24)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: C<int, String>
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: C<int, String>
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_generic_unnamed_imported_withPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C<K, V> {
  const C();
}
''');
    var library = await buildLibrary(r'''
import 'a.dart' as p;

const V = const p.C<int, String>();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart as p (nameOffset:19) (firstTokenOffset:<null>) (offset:19)
      prefixes
        <testLibraryFragment>::@prefix::p
          fragments: @19
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:29) (firstTokenOffset:29) (offset:29)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @33
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  importPrefix: ImportPrefixReference
                    name: p @39
                    period: . @40
                    element: <testLibraryFragment>::@prefix::p
                  name: C @41
                  typeArguments: TypeArgumentList
                    leftBracket: < @42
                    arguments
                      NamedType
                        name: int @43
                        element: dart:core::@class::int
                        type: int
                      NamedType
                        name: String @48
                        element: dart:core::@class::String
                        type: String
                    rightBracket: > @54
                  element: package:test/a.dart::@class::C
                  type: C<int, String>
                element: SubstitutedConstructorElementImpl
                  baseElement: package:test/a.dart::@class::C::@constructor::new
                  substitution: {K: int, V: String}
              argumentList: ArgumentList
                leftParenthesis: ( @55
                rightParenthesis: ) @56
              staticType: C<int, String>
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @33
              constructorName: ConstructorName
                type: NamedType
                  importPrefix: ImportPrefixReference
                    name: p @39
                    period: . @40
                    element: <testLibraryFragment>::@prefix::p
                  name: C @41
                  typeArguments: TypeArgumentList
                    leftBracket: < @42
                    arguments
                      NamedType
                        name: int @43
                        element: dart:core::@class::int
                        type: int
                      NamedType
                        name: String @48
                        element: dart:core::@class::String
                        type: String
                    rightBracket: > @54
                  element: package:test/a.dart::@class::C
                  type: C<int, String>
                element: SubstitutedConstructorElementImpl
                  baseElement: package:test/a.dart::@class::C::@constructor::new
                  substitution: {K: int, V: String}
              argumentList: ArgumentList
                leftParenthesis: ( @55
                rightParenthesis: ) @56
              staticType: C<int, String>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: C<int, String>
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: C<int, String>
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_named() async {
    var library = await buildLibrary(r'''
class C {
  const C.named(bool a, int b, int c, {String d, double e});
}

const V = const C.named(true, 1, 2, d: 'ccc', e: 3.4);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          constructors
            #F2 isConst isOriginDeclaration named (nameOffset:20) (firstTokenOffset:12) (offset:20)
              element: <testLibrary>::@class::C::@constructor::named
              typeName: C
              typeNameOffset: 18
              periodOffset: 19
              formalParameters
                #F3 requiredPositional isOriginDeclaration a (nameOffset:31) (firstTokenOffset:26) (offset:31)
                  element: <testLibrary>::@class::C::@constructor::named::@formalParameter::a
                #F4 requiredPositional isOriginDeclaration b (nameOffset:38) (firstTokenOffset:34) (offset:38)
                  element: <testLibrary>::@class::C::@constructor::named::@formalParameter::b
                #F5 requiredPositional isOriginDeclaration c (nameOffset:45) (firstTokenOffset:41) (offset:45)
                  element: <testLibrary>::@class::C::@constructor::named::@formalParameter::c
                #F6 optionalNamed isOriginDeclaration d (nameOffset:56) (firstTokenOffset:49) (offset:56)
                  element: <testLibrary>::@class::C::@constructor::named::@formalParameter::d
                #F7 optionalNamed isOriginDeclaration e (nameOffset:66) (firstTokenOffset:59) (offset:66)
                  element: <testLibrary>::@class::C::@constructor::named::@formalParameter::e
      topLevelVariables
        #F8 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:80) (firstTokenOffset:80) (offset:80)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @84
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: C @90
                  element: <testLibrary>::@class::C
                  type: C
                selector: ConstructorSelector
                  period: . @91
                  name2: named @92
                element: <testLibrary>::@class::C::@constructor::named
              argumentList: ArgumentList
                leftParenthesis: ( @97
                arguments2
                  BooleanLiteral
                    literal: true @98
                    staticType: bool
                  IntegerLiteral
                    literal: 1 @104
                    staticType: int
                  IntegerLiteral
                    literal: 2 @107
                    staticType: int
                  NamedArgument
                    name: d @110
                    colon: : @111
                    argumentExpression2: SimpleStringLiteral
                      literal: 'ccc' @113
                  NamedArgument
                    name: e @120
                    colon: : @121
                    argumentExpression2: DoubleLiteral
                      literal: 3.4 @123
                      staticType: double
                rightParenthesis: ) @126
              staticType: C
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @84
              constructorName: ConstructorName
                type: NamedType
                  name: C @90
                  element: <testLibrary>::@class::C
                  type: C
                period: . @91
                name: SimpleIdentifier
                  token: named @92
                  element: <testLibrary>::@class::C::@constructor::named
                  staticType: null
                element: <testLibrary>::@class::C::@constructor::named
              argumentList: ArgumentList
                leftParenthesis: ( @97
                arguments
                  BooleanLiteral
                    literal: true @98
                    staticType: bool
                  IntegerLiteral
                    literal: 1 @104
                    staticType: int
                  IntegerLiteral
                    literal: 2 @107
                    staticType: int
                  NamedArgument
                    name: d @110
                    colon: : @111
                    argumentExpression: SimpleStringLiteral
                      literal: 'ccc' @113
                  NamedArgument
                    name: e @120
                    colon: : @121
                    argumentExpression: DoubleLiteral
                      literal: 3.4 @123
                      staticType: double
                rightParenthesis: ) @126
              staticType: C
          inducedGetter: #F9
      getters
        #F9 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:80)
          element: <testLibrary>::@getter::V
          inducingVariable: #F8
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      constructors
        isConst isOriginDeclaration named
          reference: <testLibrary>::@class::C::@constructor::named
          firstFragment: #F2
          formalParameters
            #E0 requiredPositional a
              firstFragment: #F3
              type: bool
            #E1 requiredPositional b
              firstFragment: #F4
              type: int
            #E2 requiredPositional c
              firstFragment: #F5
              type: int
            #E3 optionalNamed d
              firstFragment: #F6
              type: String
            #E4 optionalNamed e
              firstFragment: #F7
              type: double
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F8
      type: C
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F9
      returnType: C
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_named_imported() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {
  const C.named();
}
''');
    var library = await buildLibrary(r'''
import 'a.dart';

const V = const C.named();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:24) (firstTokenOffset:24) (offset:24)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @28
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: C @34
                  element: package:test/a.dart::@class::C
                  type: C
                selector: ConstructorSelector
                  period: . @35
                  name2: named @36
                element: package:test/a.dart::@class::C::@constructor::named
              argumentList: ArgumentList
                leftParenthesis: ( @41
                rightParenthesis: ) @42
              staticType: C
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @28
              constructorName: ConstructorName
                type: NamedType
                  name: C @34
                  element: package:test/a.dart::@class::C
                  type: C
                period: . @35
                name: SimpleIdentifier
                  token: named @36
                  element: package:test/a.dart::@class::C::@constructor::named
                  staticType: null
                element: package:test/a.dart::@class::C::@constructor::named
              argumentList: ArgumentList
                leftParenthesis: ( @41
                rightParenthesis: ) @42
              staticType: C
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:24)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: C
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: C
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_named_imported_withPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {
  const C.named();
}
''');
    var library = await buildLibrary(r'''
import 'a.dart' as p;

const V = const p.C.named();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart as p (nameOffset:19) (firstTokenOffset:<null>) (offset:19)
      prefixes
        <testLibraryFragment>::@prefix::p
          fragments: @19
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:29) (firstTokenOffset:29) (offset:29)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @33
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  importPrefix: ImportPrefixReference
                    name: p @39
                    period: . @40
                    element: <testLibraryFragment>::@prefix::p
                  name: C @41
                  element: package:test/a.dart::@class::C
                  type: C
                selector: ConstructorSelector
                  period: . @42
                  name2: named @43
                element: package:test/a.dart::@class::C::@constructor::named
              argumentList: ArgumentList
                leftParenthesis: ( @48
                rightParenthesis: ) @49
              staticType: C
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @33
              constructorName: ConstructorName
                type: NamedType
                  importPrefix: ImportPrefixReference
                    name: p @39
                    period: . @40
                    element: <testLibraryFragment>::@prefix::p
                  name: C @41
                  element: package:test/a.dart::@class::C
                  type: C
                period: . @42
                name: SimpleIdentifier
                  token: named @43
                  element: package:test/a.dart::@class::C::@constructor::named
                  staticType: null
                element: package:test/a.dart::@class::C::@constructor::named
              argumentList: ArgumentList
                leftParenthesis: ( @48
                rightParenthesis: ) @49
              staticType: C
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: C
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: C
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_named_unresolved() async {
    var library = await buildLibrary(r'''
class C {}

const V = const C.named();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          constructors
            #F2 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
      topLevelVariables
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:18) (firstTokenOffset:18) (offset:18)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @22
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: C @28
                  element: <testLibrary>::@class::C
                  type: C
                selector: ConstructorSelector
                  period: . @29
                  name2: named @30
                element: <null>
              argumentList: ArgumentList
                leftParenthesis: ( @35
                rightParenthesis: ) @36
              staticType: C
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @22
              constructorName: ConstructorName
                type: NamedType
                  name: C @28
                  element: <testLibrary>::@class::C
                  type: C
                period: . @29
                name: SimpleIdentifier
                  token: named @30
                  element: <null>
                  staticType: null
                element: <null>
              argumentList: ArgumentList
                leftParenthesis: ( @35
                rightParenthesis: ) @36
              staticType: C
          inducedGetter: #F4
      getters
        #F4 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:18)
          element: <testLibrary>::@getter::V
          inducingVariable: #F3
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F2
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F3
      type: C
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F4
      returnType: C
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_named_unresolved2() async {
    var library = await buildLibrary(r'''
const V = const C.named();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @10
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  importPrefix: ImportPrefixReference
                    name: C @16
                    period: . @17
                    element: <null>
                  name: named @18
                  element: <null>
                  type: InvalidType
                element: <null>
              argumentList: ArgumentList
                leftParenthesis: ( @23
                rightParenthesis: ) @24
              staticType: InvalidType
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @10
              constructorName: ConstructorName
                type: NamedType
                  importPrefix: ImportPrefixReference
                    name: C @16
                    period: . @17
                    element: <null>
                  name: named @18
                  element: <null>
                  type: InvalidType
                element: <null>
              argumentList: ArgumentList
                leftParenthesis: ( @23
                rightParenthesis: ) @24
              staticType: InvalidType
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: InvalidType
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_named_unresolved3() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {
}
''');
    var library = await buildLibrary(r'''
import 'a.dart' as p;

const V = const p.C.named();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart as p (nameOffset:19) (firstTokenOffset:<null>) (offset:19)
      prefixes
        <testLibraryFragment>::@prefix::p
          fragments: @19
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:29) (firstTokenOffset:29) (offset:29)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @33
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  importPrefix: ImportPrefixReference
                    name: p @39
                    period: . @40
                    element: <testLibraryFragment>::@prefix::p
                  name: C @41
                  element: package:test/a.dart::@class::C
                  type: C
                selector: ConstructorSelector
                  period: . @42
                  name2: named @43
                element: <null>
              argumentList: ArgumentList
                leftParenthesis: ( @48
                rightParenthesis: ) @49
              staticType: C
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @33
              constructorName: ConstructorName
                type: NamedType
                  importPrefix: ImportPrefixReference
                    name: p @39
                    period: . @40
                    element: <testLibraryFragment>::@prefix::p
                  name: C @41
                  element: package:test/a.dart::@class::C
                  type: C
                period: . @42
                name: SimpleIdentifier
                  token: named @43
                  element: <null>
                  staticType: null
                element: <null>
              argumentList: ArgumentList
                leftParenthesis: ( @48
                rightParenthesis: ) @49
              staticType: C
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: C
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: C
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_named_unresolved4() async {
    newFile('$testPackageLibPath/a.dart', r'''
''');
    var library = await buildLibrary(r'''
import 'a.dart' as p;

const V = const p.C.named();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart as p (nameOffset:19) (firstTokenOffset:<null>) (offset:19)
      prefixes
        <testLibraryFragment>::@prefix::p
          fragments: @19
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:29) (firstTokenOffset:29) (offset:29)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @33
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  importPrefix: ImportPrefixReference
                    name: p @39
                    period: . @40
                    element: <testLibraryFragment>::@prefix::p
                  name: C @41
                  element: <null>
                  type: InvalidType
                selector: ConstructorSelector
                  period: . @42
                  name2: named @43
                element: <null>
              argumentList: ArgumentList
                leftParenthesis: ( @48
                rightParenthesis: ) @49
              staticType: InvalidType
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @33
              constructorName: ConstructorName
                type: NamedType
                  importPrefix: ImportPrefixReference
                    name: p @39
                    period: . @40
                    element: <testLibraryFragment>::@prefix::p
                  name: C @41
                  element: <null>
                  type: InvalidType
                period: . @42
                name: SimpleIdentifier
                  token: named @43
                  element: <null>
                  staticType: null
                element: <null>
              argumentList: ArgumentList
                leftParenthesis: ( @48
                rightParenthesis: ) @49
              staticType: InvalidType
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: InvalidType
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_named_unresolved5() async {
    var library = await buildLibrary(r'''
const V = const p.C.named();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @10
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  importPrefix: ImportPrefixReference
                    name: p @16
                    period: . @17
                    element: <null>
                  name: C @18
                  element: <null>
                  type: InvalidType
                selector: ConstructorSelector
                  period: . @19
                  name2: named @20
                element: <null>
              argumentList: ArgumentList
                leftParenthesis: ( @25
                rightParenthesis: ) @26
              staticType: InvalidType
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @10
              constructorName: ConstructorName
                type: NamedType
                  importPrefix: ImportPrefixReference
                    name: p @16
                    period: . @17
                    element: <null>
                  name: C @18
                  element: <null>
                  type: InvalidType
                period: . @19
                name: SimpleIdentifier
                  token: named @20
                  element: <null>
                  staticType: null
                element: <null>
              argumentList: ArgumentList
                leftParenthesis: ( @25
                rightParenthesis: ) @26
              staticType: InvalidType
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: InvalidType
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_named_unresolved6() async {
    var library = await buildLibrary(r'''
class C<T> {}

const V = const C.named();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          typeParameters
            #F2 T (nameOffset:8) (firstTokenOffset:8) (offset:8)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
      topLevelVariables
        #F4 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:21) (firstTokenOffset:21) (offset:21)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @25
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: C @31
                  element: <testLibrary>::@class::C
                  type: C<dynamic>
                selector: ConstructorSelector
                  period: . @32
                  name2: named @33
                element: <null>
              argumentList: ArgumentList
                leftParenthesis: ( @38
                rightParenthesis: ) @39
              staticType: C<dynamic>
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @25
              constructorName: ConstructorName
                type: NamedType
                  name: C @31
                  element: <testLibrary>::@class::C
                  type: C<dynamic>
                period: . @32
                name: SimpleIdentifier
                  token: named @33
                  element: <null>
                  staticType: null
                element: <null>
              argumentList: ArgumentList
                leftParenthesis: ( @38
                rightParenthesis: ) @39
              staticType: C<dynamic>
          inducedGetter: #F5
      getters
        #F5 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:21)
          element: <testLibrary>::@getter::V
          inducingVariable: #F4
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F3
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F4
      type: C<dynamic>
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F5
      returnType: C<dynamic>
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_onDeclaration_generic() async {
    var library = await buildLibrary(r'''
class A<U> {
  final Object? f;
  const A._(this.f);
}

extension E<T> on A<List<T>> {
  const factory named(T t) = A<List<T>>._;
}

const x = A.named(0);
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
            #F2 U (nameOffset:8) (firstTokenOffset:8) (offset:8)
              element: #E0 U
          fields
            #F3 isFinal isOriginDeclaration f (nameOffset:29) (firstTokenOffset:29) (offset:29)
              element: <testLibrary>::@class::A::@field::f
              inducedGetter: #F4
          constructors
            #F5 isComplete isConst isOriginDeclaration _ (nameOffset:42) (firstTokenOffset:34) (offset:42)
              element: <testLibrary>::@class::A::@constructor::_
              typeName: A
              typeNameOffset: 40
              periodOffset: 41
              formalParameters
                #F6 requiredPositional hasImplicitType isFinal isOriginDeclaration this.f (nameOffset:49) (firstTokenOffset:44) (offset:49)
                  element: <testLibrary>::@class::A::@constructor::_::@formalParameter::f
          getters
            #F4 isComplete isOriginVariable f (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
              element: <testLibrary>::@class::A::@getter::f
              inducingVariable: #F3
      extensions
        #F7 extension E (nameOffset:66) (firstTokenOffset:56) (offset:66)
          element: <testLibrary>::@extension::E
          typeParameters
            #F8 T (nameOffset:68) (firstTokenOffset:68) (offset:68)
              element: #E1 T
          constructors
            #F9 isComplete isConst isFactory isOriginDeclaration isRedirecting named (nameOffset:103) (firstTokenOffset:89) (offset:103)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 95
              typeName: null
              formalParameters
                #F10 requiredPositional isOriginDeclaration t (nameOffset:111) (firstTokenOffset:109) (offset:111)
                  element: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
      topLevelVariables
        #F11 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:139) (firstTokenOffset:139) (offset:139)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: A @143
                  element: <testLibrary>::@class::A
                  type: A<List<int>>
                selector: ConstructorSelector
                  period: . @144
                  name2: named @145
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@extension::E::@constructor::named
                  substitution: {T: int}
              argumentList: ArgumentList
                leftParenthesis: ( @150
                arguments2
                  IntegerLiteral
                    literal: 0 @151
                    staticType: int
                rightParenthesis: ) @152
              staticType: A<List<int>>
          constantInitializer: expression_1
            InstanceCreationExpression
              constructorName: ConstructorName
                type: NamedType
                  name: A @143
                  element: <testLibrary>::@class::A
                  type: A<List<int>>
                period: . @144
                name: SimpleIdentifier
                  token: named @145
                  element: SubstitutedConstructorElementImpl
                    baseElement: <testLibrary>::@extension::E::@constructor::named
                    substitution: {T: int}
                  staticType: null
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@extension::E::@constructor::named
                  substitution: {T: int}
              argumentList: ArgumentList
                leftParenthesis: ( @150
                arguments
                  IntegerLiteral
                    literal: 0 @151
                    staticType: int
                rightParenthesis: ) @152
              staticType: A<List<int>>
          inducedGetter: #F12
      getters
        #F12 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:139)
          element: <testLibrary>::@getter::x
          inducingVariable: #F11
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 U
          firstFragment: #F2
      fields
        isFinal isOriginDeclaration f
          reference: <testLibrary>::@class::A::@field::f
          firstFragment: #F3
          type: Object?
          getter: <testLibrary>::@class::A::@getter::f
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration _
          reference: <testLibrary>::@class::A::@constructor::_
          firstFragment: #F5
          formalParameters
            #E2 requiredPositional hasImplicitType isFinal this.f
              firstFragment: #F6
              type: Object?
              field: <testLibrary>::@class::A::@field::f
      getters
        isOriginVariable f
          reference: <testLibrary>::@class::A::@getter::f
          firstFragment: #F4
          returnType: Object?
          variable: <testLibrary>::@class::A::@field::f
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F7
      typeParameters
        #E1 T
          firstFragment: #F8
      extendedType: A<List<T>>
      onDeclaration: <testLibrary>::@class::A
      constructors
        hasEnclosingTypeParameterReference isConst isFactory isOriginDeclaration isRedirecting named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F9
          formalParameters
            #E3 requiredPositional t
              firstFragment: #F10
              type: T
          returnType: A<List<T>>
          redirectedConstructor: SubstitutedConstructorElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::_
            substitution: {U: List<T>}
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F11
      type: A<List<int>>
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F12
      returnType: A<List<int>>
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_invokeConstructor_onDeclaration_generic_withTypeArguments() async {
    var library = await buildLibrary(r'''
class A<U> {
  final Object? f;
  const A._(this.f);
}

extension E<T> on A<List<T>> {
  const factory named(T t) = A<List<T>>._;
}

const x = A<List<num>>.named(0);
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
            #F2 U (nameOffset:8) (firstTokenOffset:8) (offset:8)
              element: #E0 U
          fields
            #F3 isFinal isOriginDeclaration f (nameOffset:29) (firstTokenOffset:29) (offset:29)
              element: <testLibrary>::@class::A::@field::f
              inducedGetter: #F4
          constructors
            #F5 isComplete isConst isOriginDeclaration _ (nameOffset:42) (firstTokenOffset:34) (offset:42)
              element: <testLibrary>::@class::A::@constructor::_
              typeName: A
              typeNameOffset: 40
              periodOffset: 41
              formalParameters
                #F6 requiredPositional hasImplicitType isFinal isOriginDeclaration this.f (nameOffset:49) (firstTokenOffset:44) (offset:49)
                  element: <testLibrary>::@class::A::@constructor::_::@formalParameter::f
          getters
            #F4 isComplete isOriginVariable f (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
              element: <testLibrary>::@class::A::@getter::f
              inducingVariable: #F3
      extensions
        #F7 extension E (nameOffset:66) (firstTokenOffset:56) (offset:66)
          element: <testLibrary>::@extension::E
          typeParameters
            #F8 T (nameOffset:68) (firstTokenOffset:68) (offset:68)
              element: #E1 T
          constructors
            #F9 isComplete isConst isFactory isOriginDeclaration isRedirecting named (nameOffset:103) (firstTokenOffset:89) (offset:103)
              element: <testLibrary>::@extension::E::@constructor::named
              factoryKeywordOffset: 95
              typeName: null
              formalParameters
                #F10 requiredPositional isOriginDeclaration t (nameOffset:111) (firstTokenOffset:109) (offset:111)
                  element: <testLibrary>::@extension::E::@constructor::named::@formalParameter::t
      topLevelVariables
        #F11 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:139) (firstTokenOffset:139) (offset:139)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: A @143
                  typeArguments: TypeArgumentList
                    leftBracket: < @144
                    arguments
                      NamedType
                        name: List @145
                        typeArguments: TypeArgumentList
                          leftBracket: < @149
                          arguments
                            NamedType
                              name: num @150
                              element: dart:core::@class::num
                              type: num
                          rightBracket: > @153
                        element: dart:core::@class::List
                        type: List<num>
                    rightBracket: > @154
                  element: <testLibrary>::@class::A
                  type: A<List<num>>
                selector: ConstructorSelector
                  period: . @155
                  name2: named @156
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@extension::E::@constructor::named
                  substitution: {T: num}
              argumentList: ArgumentList
                leftParenthesis: ( @161
                arguments2
                  IntegerLiteral
                    literal: 0 @162
                    staticType: int
                rightParenthesis: ) @163
              staticType: A<List<num>>
          constantInitializer: expression_1
            InstanceCreationExpression
              constructorName: ConstructorName
                type: NamedType
                  name: A @143
                  typeArguments: TypeArgumentList
                    leftBracket: < @144
                    arguments
                      NamedType
                        name: List @145
                        typeArguments: TypeArgumentList
                          leftBracket: < @149
                          arguments
                            NamedType
                              name: num @150
                              element: dart:core::@class::num
                              type: num
                          rightBracket: > @153
                        element: dart:core::@class::List
                        type: List<num>
                    rightBracket: > @154
                  element: <testLibrary>::@class::A
                  type: A<List<num>>
                period: . @155
                name: SimpleIdentifier
                  token: named @156
                  element: SubstitutedConstructorElementImpl
                    baseElement: <testLibrary>::@extension::E::@constructor::named
                    substitution: {T: num}
                  staticType: null
                element: SubstitutedConstructorElementImpl
                  baseElement: <testLibrary>::@extension::E::@constructor::named
                  substitution: {T: num}
              argumentList: ArgumentList
                leftParenthesis: ( @161
                arguments
                  IntegerLiteral
                    literal: 0 @162
                    staticType: int
                rightParenthesis: ) @163
              staticType: A<List<num>>
          inducedGetter: #F12
      getters
        #F12 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:139)
          element: <testLibrary>::@getter::x
          inducingVariable: #F11
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      typeParameters
        #E0 U
          firstFragment: #F2
      fields
        isFinal isOriginDeclaration f
          reference: <testLibrary>::@class::A::@field::f
          firstFragment: #F3
          type: Object?
          getter: <testLibrary>::@class::A::@getter::f
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration _
          reference: <testLibrary>::@class::A::@constructor::_
          firstFragment: #F5
          formalParameters
            #E2 requiredPositional hasImplicitType isFinal this.f
              firstFragment: #F6
              type: Object?
              field: <testLibrary>::@class::A::@field::f
      getters
        isOriginVariable f
          reference: <testLibrary>::@class::A::@getter::f
          firstFragment: #F4
          returnType: Object?
          variable: <testLibrary>::@class::A::@field::f
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F7
      typeParameters
        #E1 T
          firstFragment: #F8
      extendedType: A<List<T>>
      onDeclaration: <testLibrary>::@class::A
      constructors
        hasEnclosingTypeParameterReference isConst isFactory isOriginDeclaration isRedirecting named
          reference: <testLibrary>::@extension::E::@constructor::named
          firstFragment: #F9
          formalParameters
            #E3 requiredPositional t
              firstFragment: #F10
              type: T
          returnType: A<List<T>>
          redirectedConstructor: SubstitutedConstructorElementImpl
            baseElement: <testLibrary>::@class::A::@constructor::_
            substitution: {U: List<T>}
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F11
      type: A<List<num>>
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F12
      returnType: A<List<num>>
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_invokeConstructor_onDeclaration_notGeneric() async {
    var library = await buildLibrary(r'''
class A {
  const A._();
}

class B implements A {
  const B();
}

extension E on A {
  const factory () = B;
}

const x = A();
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
            #F2 isConst isOriginDeclaration _ (nameOffset:20) (firstTokenOffset:12) (offset:20)
              element: <testLibrary>::@class::A::@constructor::_
              typeName: A
              typeNameOffset: 18
              periodOffset: 19
        #F3 class B (nameOffset:34) (firstTokenOffset:28) (offset:34)
          element: <testLibrary>::@class::B
          constructors
            #F4 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:53) (offset:59)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
              typeNameOffset: 59
      extensions
        #F5 extension E (nameOffset:77) (firstTokenOffset:67) (offset:77)
          element: <testLibrary>::@extension::E
          constructors
            #F6 isComplete isConst isFactory isOriginDeclaration isRedirecting new (nameOffset:<null>) (firstTokenOffset:88) (offset:88)
              element: <testLibrary>::@extension::E::@constructor::new
              factoryKeywordOffset: 94
              typeName: null
      topLevelVariables
        #F7 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:119) (firstTokenOffset:119) (offset:119)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: A @123
                  element: <testLibrary>::@class::A
                  type: A
                element: <testLibrary>::@extension::E::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: ( @124
                rightParenthesis: ) @125
              staticType: A
          constantInitializer: expression_1
            InstanceCreationExpression
              constructorName: ConstructorName
                type: NamedType
                  name: A @123
                  element: <testLibrary>::@class::A
                  type: A
                element: <testLibrary>::@extension::E::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: ( @124
                rightParenthesis: ) @125
              staticType: A
          inducedGetter: #F8
      getters
        #F8 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:119)
          element: <testLibrary>::@getter::x
          inducingVariable: #F7
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isConst isOriginDeclaration _
          reference: <testLibrary>::@class::A::@constructor::_
          firstFragment: #F2
    isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F3
      interfaces
        A
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F4
  extensions
    extension E
      reference: <testLibrary>::@extension::E
      firstFragment: #F5
      extendedType: A
      onDeclaration: <testLibrary>::@class::A
      constructors
        isConst isFactory isOriginDeclaration isRedirecting new
          reference: <testLibrary>::@extension::E::@constructor::new
          firstFragment: #F6
          returnType: A
          redirectedConstructor: <testLibrary>::@class::B::@constructor::new
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F7
      type: A
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F8
      returnType: A
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_invokeConstructor_typeAlias_generic_class_notGeneric() async {
    var library = await buildLibrary(r'''
class A {
  const A();
}

typedef X<T> = A;

const x = X<int>();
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
            #F2 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:18)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
              typeNameOffset: 18
      typeAliases
        #F3 X (nameOffset:34) (firstTokenOffset:26) (offset:34)
          element: <testLibrary>::@typeAlias::X
          typeParameters
            #F4 T (nameOffset:36) (firstTokenOffset:36) (offset:36)
              element: #E0 T
      topLevelVariables
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:51) (firstTokenOffset:51) (offset:51)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: X @55
                  typeArguments: TypeArgumentList
                    leftBracket: < @56
                    arguments
                      NamedType
                        name: int @57
                        element: dart:core::@class::int
                        type: int
                    rightBracket: > @60
                  element: <testLibrary>::@typeAlias::X
                  type: A
                element: <testLibrary>::@class::A::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: ( @61
                rightParenthesis: ) @62
              staticType: A
          constantInitializer: expression_1
            InstanceCreationExpression
              constructorName: ConstructorName
                type: NamedType
                  name: X @55
                  typeArguments: TypeArgumentList
                    leftBracket: < @56
                    arguments
                      NamedType
                        name: int @57
                        element: dart:core::@class::int
                        type: int
                    rightBracket: > @60
                  element: <testLibrary>::@typeAlias::X
                  type: A
                element: <testLibrary>::@class::A::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: ( @61
                rightParenthesis: ) @62
              staticType: A
          inducedGetter: #F6
      getters
        #F6 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:51)
          element: <testLibrary>::@getter::x
          inducingVariable: #F5
  classes
    isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F2
  typeAliases
    isSimplyBounded X
      reference: <testLibrary>::@typeAlias::X
      firstFragment: #F3
      typeParameters
        #E0 T
          firstFragment: #F4
          variance: unrelated
      aliasedType: A
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F5
      type: A
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F6
      returnType: A
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_invokeConstructor_unnamed() async {
    var library = await buildLibrary(r'''
class C {
  const C();
}

const V = const C();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          constructors
            #F2 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:12) (offset:18)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
              typeNameOffset: 18
      topLevelVariables
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:32) (firstTokenOffset:32) (offset:32)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @36
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: C @42
                  element: <testLibrary>::@class::C
                  type: C
                element: <testLibrary>::@class::C::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: ( @43
                rightParenthesis: ) @44
              staticType: C
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @36
              constructorName: ConstructorName
                type: NamedType
                  name: C @42
                  element: <testLibrary>::@class::C
                  type: C
                element: <testLibrary>::@class::C::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: ( @43
                rightParenthesis: ) @44
              staticType: C
          inducedGetter: #F4
      getters
        #F4 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:32)
          element: <testLibrary>::@getter::V
          inducingVariable: #F3
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F2
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F3
      type: C
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F4
      returnType: C
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_unnamed_imported() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {
  const C();
}
''');
    var library = await buildLibrary(r'''
import 'a.dart';

const V = const C();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:24) (firstTokenOffset:24) (offset:24)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @28
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: C @34
                  element: package:test/a.dart::@class::C
                  type: C
                element: package:test/a.dart::@class::C::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: ( @35
                rightParenthesis: ) @36
              staticType: C
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @28
              constructorName: ConstructorName
                type: NamedType
                  name: C @34
                  element: package:test/a.dart::@class::C
                  type: C
                element: package:test/a.dart::@class::C::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: ( @35
                rightParenthesis: ) @36
              staticType: C
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:24)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: C
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: C
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_unnamed_imported_withPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {
  const C();
}
''');
    var library = await buildLibrary(r'''
import 'a.dart' as p;

const V = const p.C();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart as p (nameOffset:19) (firstTokenOffset:<null>) (offset:19)
      prefixes
        <testLibraryFragment>::@prefix::p
          fragments: @19
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:29) (firstTokenOffset:29) (offset:29)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @33
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  importPrefix: ImportPrefixReference
                    name: p @39
                    period: . @40
                    element: <testLibraryFragment>::@prefix::p
                  name: C @41
                  element: package:test/a.dart::@class::C
                  type: C
                element: package:test/a.dart::@class::C::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: ( @42
                rightParenthesis: ) @43
              staticType: C
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @33
              constructorName: ConstructorName
                type: NamedType
                  importPrefix: ImportPrefixReference
                    name: p @39
                    period: . @40
                    element: <testLibraryFragment>::@prefix::p
                  name: C @41
                  element: package:test/a.dart::@class::C
                  type: C
                element: package:test/a.dart::@class::C::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: ( @42
                rightParenthesis: ) @43
              staticType: C
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: C
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: C
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_unnamed_unresolved() async {
    var library = await buildLibrary(r'''
const V = const C();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @10
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: C @16
                  element: <null>
                  type: InvalidType
                element: <null>
              argumentList: ArgumentList
                leftParenthesis: ( @17
                rightParenthesis: ) @18
              staticType: InvalidType
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @10
              constructorName: ConstructorName
                type: NamedType
                  name: C @16
                  element: <null>
                  type: InvalidType
                element: <null>
              argumentList: ArgumentList
                leftParenthesis: ( @17
                rightParenthesis: ) @18
              staticType: InvalidType
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: InvalidType
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_unnamed_unresolved2() async {
    newFile('$testPackageLibPath/a.dart', r'''
''');
    var library = await buildLibrary(r'''
import 'a.dart' as p;

const V = const p.C();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart as p (nameOffset:19) (firstTokenOffset:<null>) (offset:19)
      prefixes
        <testLibraryFragment>::@prefix::p
          fragments: @19
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:29) (firstTokenOffset:29) (offset:29)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @33
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  importPrefix: ImportPrefixReference
                    name: p @39
                    period: . @40
                    element: <testLibraryFragment>::@prefix::p
                  name: C @41
                  element: <null>
                  type: InvalidType
                element: <null>
              argumentList: ArgumentList
                leftParenthesis: ( @42
                rightParenthesis: ) @43
              staticType: InvalidType
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @33
              constructorName: ConstructorName
                type: NamedType
                  importPrefix: ImportPrefixReference
                    name: p @39
                    period: . @40
                    element: <testLibraryFragment>::@prefix::p
                  name: C @41
                  element: <null>
                  type: InvalidType
                element: <null>
              argumentList: ArgumentList
                leftParenthesis: ( @42
                rightParenthesis: ) @43
              staticType: InvalidType
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: InvalidType
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_invokeConstructor_unnamed_unresolved3() async {
    var library = await buildLibrary(r'''
const V = const p.C();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              keyword: const @10
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  importPrefix: ImportPrefixReference
                    name: p @16
                    period: . @17
                    element: <null>
                  name: C @18
                  element: <null>
                  type: InvalidType
                element: <null>
              argumentList: ArgumentList
                leftParenthesis: ( @19
                rightParenthesis: ) @20
              staticType: InvalidType
          constantInitializer: expression_1
            InstanceCreationExpression
              keyword: const @10
              constructorName: ConstructorName
                type: NamedType
                  importPrefix: ImportPrefixReference
                    name: p @16
                    period: . @17
                    element: <null>
                  name: C @18
                  element: <null>
                  type: InvalidType
                element: <null>
              argumentList: ArgumentList
                leftParenthesis: ( @19
                rightParenthesis: ) @20
              staticType: InvalidType
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: InvalidType
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_isExpression() async {
    var library = await buildLibrary(r'''
const a = 0;
const b = a is int;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            IntegerLiteral
              literal: 0 @10
              staticType: int
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:19) (firstTokenOffset:19) (offset:19)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_1
            IsExpression
              expression2: UnqualifiedNameExpression
                name: a @23
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@getter::a
                  type: int
                staticType: int
              expression(v1): SimpleIdentifier
                token: a @23
                element: <testLibrary>::@getter::a
                staticType: int
              isOperator: is @25
              type: NamedType
                name: int @28
                element: dart:core::@class::int
                type: int
              staticType: bool
          inducedGetter: #F4
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:19)
          element: <testLibrary>::@getter::b
          inducingVariable: #F3
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F3
      type: bool
      constantInitializer2: expression_1
      getter: <testLibrary>::@getter::b
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::a
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F4
      returnType: bool
      variable: <testLibrary>::@topLevelVariable::b
''');
  }

  test_const_length_ofClassConstField() async {
    var library = await buildLibrary(r'''
class C {
  static const String F = '';
}

const int v = C.F.length;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          fields
            #F2 hasInitializer isConst isOriginDeclaration isStatic F (nameOffset:32) (firstTokenOffset:32) (offset:32)
              element: <testLibrary>::@class::C::@field::F
              constantInitializer2: expression_0
                SimpleStringLiteral
                  literal: '' @36
              inducedGetter: #F3
          constructors
            #F4 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
          getters
            #F3 isComplete isOriginVariable isStatic F (nameOffset:<null>) (firstTokenOffset:<null>) (offset:32)
              element: <testLibrary>::@class::C::@getter::F
              inducingVariable: #F2
      topLevelVariables
        #F5 hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:53) (firstTokenOffset:53) (offset:53)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_1
            ReceiverPropertyExtraction
              receiver: ReceiverPropertyExtraction
                receiver: StaticQualifier
                  name: C @57
                  element: <testLibrary>::@class::C
                operator: . @58
                name: F @59
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@class::C::@getter::F
                  type: String
                staticType: String
              operator: . @60
              name: length @61
              resolution: GetterInvocationResolution
                element: dart:core::@class::String::@getter::length
                type: int
              staticType: int
          constantInitializer: expression_2
            PropertyAccess
              target: PrefixedIdentifier
                prefix: SimpleIdentifier
                  token: C @57
                  element: <testLibrary>::@class::C
                  staticType: null
                period: . @58
                identifier: SimpleIdentifier
                  token: F @59
                  element: <testLibrary>::@class::C::@getter::F
                  staticType: String
                element: <testLibrary>::@class::C::@getter::F
                staticType: String
              operator: . @60
              propertyName: SimpleIdentifier
                token: length @61
                element: dart:core::@class::String::@getter::length
                staticType: int
              staticType: int
          inducedGetter: #F6
      getters
        #F6 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:53)
          element: <testLibrary>::@getter::v
          inducingVariable: #F5
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      fields
        hasInitializer isConst isOriginDeclaration isStatic F
          reference: <testLibrary>::@class::C::@field::F
          firstFragment: #F2
          type: String
          constantInitializer2: expression_0
          getter: <testLibrary>::@class::C::@getter::F
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F4
      getters
        isOriginVariable isStatic F
          reference: <testLibrary>::@class::C::@getter::F
          firstFragment: #F3
          returnType: String
          variable: <testLibrary>::@class::C::@field::F
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F5
      type: int
      constantInitializer2: expression_1
      constantInitializer: expression_2
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F6
      returnType: int
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_length_ofClassConstField_imported() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {
  static const String F = '';
}
''');
    var library = await buildLibrary(r'''
import 'a.dart';

const int v = C.F.length;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:28) (firstTokenOffset:28) (offset:28)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            ReceiverPropertyExtraction
              receiver: ReceiverPropertyExtraction
                receiver: StaticQualifier
                  name: C @32
                  element: package:test/a.dart::@class::C
                operator: . @33
                name: F @34
                resolution: GetterInvocationResolution
                  element: package:test/a.dart::@class::C::@getter::F
                  type: String
                staticType: String
              operator: . @35
              name: length @36
              resolution: GetterInvocationResolution
                element: dart:core::@class::String::@getter::length
                type: int
              staticType: int
          constantInitializer: expression_1
            PropertyAccess
              target: PrefixedIdentifier
                prefix: SimpleIdentifier
                  token: C @32
                  element: package:test/a.dart::@class::C
                  staticType: null
                period: . @33
                identifier: SimpleIdentifier
                  token: F @34
                  element: package:test/a.dart::@class::C::@getter::F
                  staticType: String
                element: package:test/a.dart::@class::C::@getter::F
                staticType: String
              operator: . @35
              propertyName: SimpleIdentifier
                token: length @36
                element: dart:core::@class::String::@getter::length
                staticType: int
              staticType: int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:28)
          element: <testLibrary>::@getter::v
          inducingVariable: #F1
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_length_ofClassConstField_imported_withPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {
  static const String F = '';
}
''');
    var library = await buildLibrary(r'''
import 'a.dart' as p;

const int v = p.C.F.length;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart as p (nameOffset:19) (firstTokenOffset:<null>) (offset:19)
      prefixes
        <testLibraryFragment>::@prefix::p
          fragments: @19
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:33) (firstTokenOffset:33) (offset:33)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            ReceiverPropertyExtraction
              receiver: ReceiverPropertyExtraction
                receiver: StaticQualifier
                  importPrefix: ImportPrefixReference
                    name: p @37
                    period: . @38
                    element: <testLibraryFragment>::@prefix::p
                  name: C @39
                  element: package:test/a.dart::@class::C
                operator: . @40
                name: F @41
                resolution: GetterInvocationResolution
                  element: package:test/a.dart::@class::C::@getter::F
                  type: String
                staticType: String
              operator: . @42
              name: length @43
              resolution: GetterInvocationResolution
                element: dart:core::@class::String::@getter::length
                type: int
              staticType: int
          constantInitializer: expression_1
            PropertyAccess
              target: PropertyAccess
                target: PrefixedIdentifier
                  prefix: SimpleIdentifier
                    token: p @37
                    element: <testLibraryFragment>::@prefix::p
                    staticType: null
                  period: . @38
                  identifier: SimpleIdentifier
                    token: C @39
                    element: package:test/a.dart::@class::C
                    staticType: null
                  element: package:test/a.dart::@class::C
                  staticType: null
                operator: . @40
                propertyName: SimpleIdentifier
                  token: F @41
                  element: package:test/a.dart::@class::C::@getter::F
                  staticType: String
                staticType: String
              operator: . @42
              propertyName: SimpleIdentifier
                token: length @43
                element: dart:core::@class::String::@getter::length
                staticType: int
              staticType: int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:33)
          element: <testLibrary>::@getter::v
          inducingVariable: #F1
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_length_ofStringLiteral() async {
    var library = await buildLibrary(r'''
const v = 'abc'.length;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            ReceiverPropertyExtraction
              receiver: SimpleStringLiteral
                literal: 'abc' @10
              operator: . @15
              name: length @16
              resolution: GetterInvocationResolution
                element: dart:core::@class::String::@getter::length
                type: int
              staticType: int
          constantInitializer: expression_1
            PropertyAccess
              target: SimpleStringLiteral
                literal: 'abc' @10
              operator: . @15
              propertyName: SimpleIdentifier
                token: length @16
                element: dart:core::@class::String::@getter::length
                staticType: int
              staticType: int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::v
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_length_ofTopLevelVariable() async {
    var library = await buildLibrary(r'''
const String S = 'abc';
const v = S.length;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic S (nameOffset:13) (firstTokenOffset:13) (offset:13)
          element: <testLibrary>::@topLevelVariable::S
          constantInitializer2: expression_0
            SimpleStringLiteral
              literal: 'abc' @17
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:30) (firstTokenOffset:30) (offset:30)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_1
            ReceiverPropertyExtraction
              receiver: UnqualifiedNameExpression
                name: S @34
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@getter::S
                  type: String
                staticType: String
              operator: . @35
              name: length @36
              resolution: GetterInvocationResolution
                element: dart:core::@class::String::@getter::length
                type: int
              staticType: int
          constantInitializer: expression_2
            PrefixedIdentifier
              prefix: SimpleIdentifier
                token: S @34
                element: <testLibrary>::@getter::S
                staticType: String
              period: . @35
              identifier: SimpleIdentifier
                token: length @36
                element: dart:core::@class::String::@getter::length
                staticType: int
              element: dart:core::@class::String::@getter::length
              staticType: int
          inducedGetter: #F4
      getters
        #F2 isComplete isOriginVariable isStatic S (nameOffset:<null>) (firstTokenOffset:<null>) (offset:13)
          element: <testLibrary>::@getter::S
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:30)
          element: <testLibrary>::@getter::v
          inducingVariable: #F3
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic S
      reference: <testLibrary>::@topLevelVariable::S
      firstFragment: #F1
      type: String
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::S
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F3
      type: int
      constantInitializer2: expression_1
      constantInitializer: expression_2
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic S
      reference: <testLibrary>::@getter::S
      firstFragment: #F2
      returnType: String
      variable: <testLibrary>::@topLevelVariable::S
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F4
      returnType: int
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_length_ofTopLevelVariable_imported() async {
    newFile('$testPackageLibPath/a.dart', r'''
const String S = 'abc';
''');
    var library = await buildLibrary(r'''
import 'a.dart';

const v = S.length;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:24) (firstTokenOffset:24) (offset:24)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            ReceiverPropertyExtraction
              receiver: UnqualifiedNameExpression
                name: S @28
                resolution: GetterInvocationResolution
                  element: package:test/a.dart::@getter::S
                  type: String
                staticType: String
              operator: . @29
              name: length @30
              resolution: GetterInvocationResolution
                element: dart:core::@class::String::@getter::length
                type: int
              staticType: int
          constantInitializer: expression_1
            PrefixedIdentifier
              prefix: SimpleIdentifier
                token: S @28
                element: package:test/a.dart::@getter::S
                staticType: String
              period: . @29
              identifier: SimpleIdentifier
                token: length @30
                element: dart:core::@class::String::@getter::length
                staticType: int
              element: dart:core::@class::String::@getter::length
              staticType: int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:24)
          element: <testLibrary>::@getter::v
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_length_ofTopLevelVariable_imported_withPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
const String S = 'abc';
''');
    var library = await buildLibrary(r'''
import 'a.dart' as p;

const v = p.S.length;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart as p (nameOffset:19) (firstTokenOffset:<null>) (offset:19)
      prefixes
        <testLibraryFragment>::@prefix::p
          fragments: @19
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:29) (firstTokenOffset:29) (offset:29)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            ReceiverPropertyExtraction
              receiver: ImportPrefixedNameExpression
                importPrefix: ImportPrefixReference
                  name: p @33
                  period: . @34
                  element: <testLibraryFragment>::@prefix::p
                name: S @35
                resolution: GetterInvocationResolution
                  element: package:test/a.dart::@getter::S
                  type: String
                staticType: String
              operator: . @36
              name: length @37
              resolution: GetterInvocationResolution
                element: dart:core::@class::String::@getter::length
                type: int
              staticType: int
          constantInitializer: expression_1
            PropertyAccess
              target: PrefixedIdentifier
                prefix: SimpleIdentifier
                  token: p @33
                  element: <testLibraryFragment>::@prefix::p
                  staticType: null
                period: . @34
                identifier: SimpleIdentifier
                  token: S @35
                  element: package:test/a.dart::@getter::S
                  staticType: String
                element: package:test/a.dart::@getter::S
                staticType: String
              operator: . @36
              propertyName: SimpleIdentifier
                token: length @37
                element: dart:core::@class::String::@getter::length
                staticType: int
              staticType: int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
          element: <testLibrary>::@getter::v
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_length_staticMethod() async {
    var library = await buildLibrary(r'''
class C {
  static int length() => 42;
}

const v = C.length;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          constructors
            #F2 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
          methods
            #F3 isComplete isOriginDeclaration isStatic length (nameOffset:23) (firstTokenOffset:12) (offset:23)
              element: <testLibrary>::@class::C::@method::length
      topLevelVariables
        #F4 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:48) (firstTokenOffset:48) (offset:48)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            ReceiverPropertyExtraction
              receiver: StaticQualifier
                name: C @52
                element: <testLibrary>::@class::C
              operator: . @53
              name: length @54
              resolution: ExecutableTearOffResolution
                element: <testLibrary>::@class::C::@method::length
                type: int Function()
              staticType: int Function()
          constantInitializer: expression_1
            PrefixedIdentifier
              prefix: SimpleIdentifier
                token: C @52
                element: <testLibrary>::@class::C
                staticType: null
              period: . @53
              identifier: SimpleIdentifier
                token: length @54
                element: <testLibrary>::@class::C::@method::length
                staticType: int Function()
              element: <testLibrary>::@class::C::@method::length
              staticType: int Function()
          inducedGetter: #F5
      getters
        #F5 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:48)
          element: <testLibrary>::@getter::v
          inducingVariable: #F4
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F2
      methods
        isOriginDeclaration isStatic length
          reference: <testLibrary>::@class::C::@method::length
          firstFragment: #F3
          returnType: int
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F4
      type: int Function()
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F5
      returnType: int Function()
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_list_if() async {
    var library = await buildLibrary(r'''
const Object x = const <int>[if (true) 1];
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:13) (firstTokenOffset:13) (offset:13)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            ListLiteral
              constKeyword: const @17
              typeArguments: TypeArgumentList
                leftBracket: < @23
                arguments
                  NamedType
                    name: int @24
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @27
              leftBracket: [ @28
              elements2
                IfElement
                  ifKeyword: if @29
                  leftParenthesis: ( @32
                  expression2: BooleanLiteral
                    literal: true @33
                    staticType: bool
                  rightParenthesis: ) @37
                  thenElement2: IntegerLiteral
                    literal: 1 @39
                    staticType: int
              rightBracket: ] @40
              staticType: List<int>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:13)
          element: <testLibrary>::@getter::x
          inducingVariable: #F1
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F1
      type: Object
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F2
      returnType: Object
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_list_if_else() async {
    var library = await buildLibrary(r'''
const Object x = const <int>[if (true) 1 else 2];
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:13) (firstTokenOffset:13) (offset:13)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            ListLiteral
              constKeyword: const @17
              typeArguments: TypeArgumentList
                leftBracket: < @23
                arguments
                  NamedType
                    name: int @24
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @27
              leftBracket: [ @28
              elements2
                IfElement
                  ifKeyword: if @29
                  leftParenthesis: ( @32
                  expression2: BooleanLiteral
                    literal: true @33
                    staticType: bool
                  rightParenthesis: ) @37
                  thenElement2: IntegerLiteral
                    literal: 1 @39
                    staticType: int
                  elseKeyword: else @41
                  elseElement2: IntegerLiteral
                    literal: 2 @46
                    staticType: int
              rightBracket: ] @47
              staticType: List<int>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:13)
          element: <testLibrary>::@getter::x
          inducingVariable: #F1
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F1
      type: Object
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F2
      returnType: Object
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_list_inferredType() async {
    // The summary needs to contain enough information so that when the constant
    // is resynthesized, the constant value can get the type that was computed
    // by type inference.
    var library = await buildLibrary(r'''
const Object x = const [1];
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:13) (firstTokenOffset:13) (offset:13)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            ListLiteral
              constKeyword: const @17
              leftBracket: [ @23
              elements2
                IntegerLiteral
                  literal: 1 @24
                  staticType: int
              rightBracket: ] @25
              staticType: List<int>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:13)
          element: <testLibrary>::@getter::x
          inducingVariable: #F1
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F1
      type: Object
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F2
      returnType: Object
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_list_spread() async {
    var library = await buildLibrary(r'''
const Object x = const <int>[
  ...<int>[1],
];
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:13) (firstTokenOffset:13) (offset:13)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            ListLiteral
              constKeyword: const @17
              typeArguments: TypeArgumentList
                leftBracket: < @23
                arguments
                  NamedType
                    name: int @24
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @27
              leftBracket: [ @28
              elements2
                SpreadElement
                  spreadOperator: ... @32
                  expression2: ListLiteral
                    typeArguments: TypeArgumentList
                      leftBracket: < @35
                      arguments
                        NamedType
                          name: int @36
                          element: dart:core::@class::int
                          type: int
                      rightBracket: > @39
                    leftBracket: [ @40
                    elements2
                      IntegerLiteral
                        literal: 1 @41
                        staticType: int
                    rightBracket: ] @42
                    staticType: List<int>
              rightBracket: ] @45
              staticType: List<int>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:13)
          element: <testLibrary>::@getter::x
          inducingVariable: #F1
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F1
      type: Object
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F2
      returnType: Object
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_list_spread_null_aware() async {
    var library = await buildLibrary(r'''
const Object x = const <int>[
  ...?<int>[1],
];
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:13) (firstTokenOffset:13) (offset:13)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            ListLiteral
              constKeyword: const @17
              typeArguments: TypeArgumentList
                leftBracket: < @23
                arguments
                  NamedType
                    name: int @24
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @27
              leftBracket: [ @28
              elements2
                SpreadElement
                  spreadOperator: ...? @32
                  expression2: ListLiteral
                    typeArguments: TypeArgumentList
                      leftBracket: < @36
                      arguments
                        NamedType
                          name: int @37
                          element: dart:core::@class::int
                          type: int
                      rightBracket: > @40
                    leftBracket: [ @41
                    elements2
                      IntegerLiteral
                        literal: 1 @42
                        staticType: int
                    rightBracket: ] @43
                    staticType: List<int>
              rightBracket: ] @46
              staticType: List<int>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:13)
          element: <testLibrary>::@getter::x
          inducingVariable: #F1
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F1
      type: Object
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F2
      returnType: Object
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_map_if() async {
    var library = await buildLibrary(r'''
const Object x = const <int, int>{if (true) 1: 2};
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:13) (firstTokenOffset:13) (offset:13)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            SetOrMapLiteral
              constKeyword: const @17
              typeArguments: TypeArgumentList
                leftBracket: < @23
                arguments
                  NamedType
                    name: int @24
                    element: dart:core::@class::int
                    type: int
                  NamedType
                    name: int @29
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @32
              leftBracket: { @33
              elements2
                IfElement
                  ifKeyword: if @34
                  leftParenthesis: ( @37
                  expression2: BooleanLiteral
                    literal: true @38
                    staticType: bool
                  rightParenthesis: ) @42
                  thenElement2: MapLiteralEntry
                    key2: IntegerLiteral
                      literal: 1 @44
                      staticType: int
                    separator: : @45
                    value2: IntegerLiteral
                      literal: 2 @47
                      staticType: int
              rightBracket: } @48
              isMap: true
              staticType: Map<int, int>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:13)
          element: <testLibrary>::@getter::x
          inducingVariable: #F1
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F1
      type: Object
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F2
      returnType: Object
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_map_inferredType() async {
    // The summary needs to contain enough information so that when the constant
    // is resynthesized, the constant value can get the type that was computed
    // by type inference.
    var library = await buildLibrary(r'''
const Object x = const {1: 1.0};
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:13) (firstTokenOffset:13) (offset:13)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            SetOrMapLiteral
              constKeyword: const @17
              leftBracket: { @23
              elements2
                MapLiteralEntry
                  key2: IntegerLiteral
                    literal: 1 @24
                    staticType: int
                  separator: : @25
                  value2: DoubleLiteral
                    literal: 1.0 @27
                    staticType: double
              rightBracket: } @30
              isMap: true
              staticType: Map<int, double>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:13)
          element: <testLibrary>::@getter::x
          inducingVariable: #F1
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F1
      type: Object
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F2
      returnType: Object
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_map_spread() async {
    var library = await buildLibrary(r'''
const Object x = const <int, int>{
  ...<int, int>{1: 2},
};
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:13) (firstTokenOffset:13) (offset:13)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            SetOrMapLiteral
              constKeyword: const @17
              typeArguments: TypeArgumentList
                leftBracket: < @23
                arguments
                  NamedType
                    name: int @24
                    element: dart:core::@class::int
                    type: int
                  NamedType
                    name: int @29
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @32
              leftBracket: { @33
              elements2
                SpreadElement
                  spreadOperator: ... @37
                  expression2: SetOrMapLiteral
                    typeArguments: TypeArgumentList
                      leftBracket: < @40
                      arguments
                        NamedType
                          name: int @41
                          element: dart:core::@class::int
                          type: int
                        NamedType
                          name: int @46
                          element: dart:core::@class::int
                          type: int
                      rightBracket: > @49
                    leftBracket: { @50
                    elements2
                      MapLiteralEntry
                        key2: IntegerLiteral
                          literal: 1 @51
                          staticType: int
                        separator: : @52
                        value2: IntegerLiteral
                          literal: 2 @54
                          staticType: int
                    rightBracket: } @55
                    isMap: true
                    staticType: Map<int, int>
              rightBracket: } @58
              isMap: true
              staticType: Map<int, int>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:13)
          element: <testLibrary>::@getter::x
          inducingVariable: #F1
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F1
      type: Object
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F2
      returnType: Object
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_map_spread_null_aware() async {
    var library = await buildLibrary(r'''
const Object x = const <int, int>{
  ...?<int, int>{1: 2},
};
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:13) (firstTokenOffset:13) (offset:13)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            SetOrMapLiteral
              constKeyword: const @17
              typeArguments: TypeArgumentList
                leftBracket: < @23
                arguments
                  NamedType
                    name: int @24
                    element: dart:core::@class::int
                    type: int
                  NamedType
                    name: int @29
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @32
              leftBracket: { @33
              elements2
                SpreadElement
                  spreadOperator: ...? @37
                  expression2: SetOrMapLiteral
                    typeArguments: TypeArgumentList
                      leftBracket: < @41
                      arguments
                        NamedType
                          name: int @42
                          element: dart:core::@class::int
                          type: int
                        NamedType
                          name: int @47
                          element: dart:core::@class::int
                          type: int
                      rightBracket: > @50
                    leftBracket: { @51
                    elements2
                      MapLiteralEntry
                        key2: IntegerLiteral
                          literal: 1 @52
                          staticType: int
                        separator: : @53
                        value2: IntegerLiteral
                          literal: 2 @55
                          staticType: int
                    rightBracket: } @56
                    isMap: true
                    staticType: Map<int, int>
              rightBracket: } @59
              isMap: true
              staticType: Map<int, int>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:13)
          element: <testLibrary>::@getter::x
          inducingVariable: #F1
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F1
      type: Object
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F2
      returnType: Object
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_methodInvocation() async {
    var library = await buildLibrary(r'''
T f<T>(T a) => a;
const b = f<int>(0);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:24) (firstTokenOffset:24) (offset:24)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_0
            UnqualifiedFunctionInvocation
              name: f @28
              typeArguments: TypeArgumentList
                leftBracket: < @29
                arguments
                  NamedType
                    name: int @30
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @33
              argumentList: ArgumentList
                leftParenthesis: ( @34
                arguments2
                  IntegerLiteral
                    literal: 0 @35
                    staticType: int
                rightParenthesis: ) @36
              resolution: ExecutableInvocationResolution
                element: <testLibrary>::@function::f
                invokeType: int Function(int)
                type: int
              staticType: int
              typeArgumentTypes
                int
          constantInitializer: expression_1
            MethodInvocation
              methodName: SimpleIdentifier
                token: f @28
                element: <testLibrary>::@function::f
                staticType: T Function<T>(T)
              typeArguments: TypeArgumentList
                leftBracket: < @29
                arguments
                  NamedType
                    name: int @30
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @33
              argumentList: ArgumentList
                leftParenthesis: ( @34
                arguments
                  IntegerLiteral
                    literal: 0 @35
                    staticType: int
                rightParenthesis: ) @36
              staticInvokeType: int Function(int)
              staticType: int
              typeArgumentTypes
                int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:24)
          element: <testLibrary>::@getter::b
          inducingVariable: #F1
      functions
        #F3 isComplete isOriginDeclaration isStatic f (nameOffset:2) (firstTokenOffset:0) (offset:2)
          element: <testLibrary>::@function::f
          typeParameters
            #F4 T (nameOffset:4) (firstTokenOffset:4) (offset:4)
              element: #E0 T
          formalParameters
            #F5 requiredPositional isOriginDeclaration a (nameOffset:9) (firstTokenOffset:7) (offset:9)
              element: <testLibrary>::@function::f::@formalParameter::a
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::b
  getters
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::b
  functions
    isOriginDeclaration isStatic f
      reference: <testLibrary>::@function::f
      firstFragment: #F3
      typeParameters
        #E0 T
          firstFragment: #F4
      formalParameters
        #E1 requiredPositional a
          firstFragment: #F5
          type: T
      returnType: T
''');
  }

  test_const_nullAssertionExpression() async {
    var library = await buildLibrary(r'''
const int? a = 0;
const b = a!;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:11) (firstTokenOffset:11) (offset:11)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            IntegerLiteral
              literal: 0 @15
              staticType: int
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:24) (firstTokenOffset:24) (offset:24)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_1
            NullAssertionExpression
              operand: UnqualifiedNameExpression
                name: a @28
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@getter::a
                  type: int?
                staticType: int?
              operator: ! @29
              staticType: int
          constantInitializer: expression_2
            PostfixExpression
              operand: SimpleIdentifier
                token: a @28
                element: <testLibrary>::@getter::a
                staticType: int?
              operator: ! @29
              element: <null>
              staticType: int
          inducedGetter: #F4
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:11)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:24)
          element: <testLibrary>::@getter::b
          inducingVariable: #F3
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: int?
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F3
      type: int
      constantInitializer2: expression_1
      constantInitializer: expression_2
      getter: <testLibrary>::@getter::b
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: int?
      variable: <testLibrary>::@topLevelVariable::a
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F4
      returnType: int
      variable: <testLibrary>::@topLevelVariable::b
''');
  }

  test_const_parameterDefaultValue_initializingFormal_functionTyped() async {
    var library = await buildLibrary(r'''
class C {
  final x;
  const C({this.x: foo});
}

int foo() => 42;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          fields
            #F2 hasImplicitType isFinal isOriginDeclaration x (nameOffset:18) (firstTokenOffset:18) (offset:18)
              element: <testLibrary>::@class::C::@field::x
              inducedGetter: #F3
          constructors
            #F4 isComplete isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:23) (offset:29)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
              typeNameOffset: 29
              formalParameters
                #F5 optionalNamed hasImplicitType isFinal isOriginDeclaration this.x (nameOffset:37) (firstTokenOffset:32) (offset:37)
                  element: <testLibrary>::@class::C::@constructor::new::@formalParameter::x
                  constantInitializer2: expression_0
                    UnqualifiedNameExpression
                      name: foo @40
                      resolution: ExecutableTearOffResolution
                        element: <testLibrary>::@function::foo
                        type: int Function()
                      staticType: int Function()
                  constantInitializer: expression_1
                    SimpleIdentifier
                      token: foo @40
                      element: <testLibrary>::@function::foo
                      staticType: int Function()
          getters
            #F3 isComplete isOriginVariable x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:18)
              element: <testLibrary>::@class::C::@getter::x
              inducingVariable: #F2
      functions
        #F6 isComplete isOriginDeclaration isStatic foo (nameOffset:54) (firstTokenOffset:50) (offset:54)
          element: <testLibrary>::@function::foo
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      fields
        hasImplicitType isFinal isOriginDeclaration x
          reference: <testLibrary>::@class::C::@field::x
          firstFragment: #F2
          type: dynamic
          getter: <testLibrary>::@class::C::@getter::x
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F4
          formalParameters
            #E0 optionalNamed hasDefaultValue hasImplicitType isFinal this.x
              firstFragment: #F5
              type: dynamic
              constantInitializer2: expression_0
              constantInitializer: expression_1
              field: <testLibrary>::@class::C::@field::x
      getters
        isOriginVariable x
          reference: <testLibrary>::@class::C::@getter::x
          firstFragment: #F3
          returnType: dynamic
          variable: <testLibrary>::@class::C::@field::x
  functions
    isOriginDeclaration isStatic foo
      reference: <testLibrary>::@function::foo
      firstFragment: #F6
      returnType: int
''');
  }

  test_const_parameterDefaultValue_initializingFormal_named() async {
    var library = await buildLibrary(r'''
class C {
  final x;
  const C({this.x: 1 + 2});
}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          fields
            #F2 hasImplicitType isFinal isOriginDeclaration x (nameOffset:18) (firstTokenOffset:18) (offset:18)
              element: <testLibrary>::@class::C::@field::x
              inducedGetter: #F3
          constructors
            #F4 isComplete isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:23) (offset:29)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
              typeNameOffset: 29
              formalParameters
                #F5 optionalNamed hasImplicitType isFinal isOriginDeclaration this.x (nameOffset:37) (firstTokenOffset:32) (offset:37)
                  element: <testLibrary>::@class::C::@constructor::new::@formalParameter::x
                  constantInitializer2: expression_0
                    BinaryOperatorInvocation
                      leftOperand: IntegerLiteral
                        literal: 1 @40
                        staticType: int
                      operator: + @42
                      rightOperand: IntegerLiteral
                        literal: 2 @44
                        staticType: int
                      binaryOperator: add
                      element: dart:core::@class::num::@method::+
                      staticType: int
                  constantInitializer: expression_1
                    BinaryExpression
                      leftOperand: IntegerLiteral
                        literal: 1 @40
                        staticType: int
                      operator: + @42
                      rightOperand: IntegerLiteral
                        literal: 2 @44
                        staticType: int
                      element: dart:core::@class::num::@method::+
                      staticInvokeType: num Function(num)
                      staticType: int
          getters
            #F3 isComplete isOriginVariable x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:18)
              element: <testLibrary>::@class::C::@getter::x
              inducingVariable: #F2
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      fields
        hasImplicitType isFinal isOriginDeclaration x
          reference: <testLibrary>::@class::C::@field::x
          firstFragment: #F2
          type: dynamic
          getter: <testLibrary>::@class::C::@getter::x
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F4
          formalParameters
            #E0 optionalNamed hasDefaultValue hasImplicitType isFinal this.x
              firstFragment: #F5
              type: dynamic
              constantInitializer2: expression_0
              constantInitializer: expression_1
              field: <testLibrary>::@class::C::@field::x
      getters
        isOriginVariable x
          reference: <testLibrary>::@class::C::@getter::x
          firstFragment: #F3
          returnType: dynamic
          variable: <testLibrary>::@class::C::@field::x
''');
  }

  test_const_parameterDefaultValue_initializingFormal_positional() async {
    var library = await buildLibrary(r'''
class C {
  final x;
  const C([this.x = 1 + 2]);
}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          fields
            #F2 hasImplicitType isFinal isOriginDeclaration x (nameOffset:18) (firstTokenOffset:18) (offset:18)
              element: <testLibrary>::@class::C::@field::x
              inducedGetter: #F3
          constructors
            #F4 isComplete isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:23) (offset:29)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
              typeNameOffset: 29
              formalParameters
                #F5 optionalPositional hasImplicitType isFinal isOriginDeclaration this.x (nameOffset:37) (firstTokenOffset:32) (offset:37)
                  element: <testLibrary>::@class::C::@constructor::new::@formalParameter::x
                  constantInitializer2: expression_0
                    BinaryOperatorInvocation
                      leftOperand: IntegerLiteral
                        literal: 1 @41
                        staticType: int
                      operator: + @43
                      rightOperand: IntegerLiteral
                        literal: 2 @45
                        staticType: int
                      binaryOperator: add
                      element: dart:core::@class::num::@method::+
                      staticType: int
                  constantInitializer: expression_1
                    BinaryExpression
                      leftOperand: IntegerLiteral
                        literal: 1 @41
                        staticType: int
                      operator: + @43
                      rightOperand: IntegerLiteral
                        literal: 2 @45
                        staticType: int
                      element: dart:core::@class::num::@method::+
                      staticInvokeType: num Function(num)
                      staticType: int
          getters
            #F3 isComplete isOriginVariable x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:18)
              element: <testLibrary>::@class::C::@getter::x
              inducingVariable: #F2
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      fields
        hasImplicitType isFinal isOriginDeclaration x
          reference: <testLibrary>::@class::C::@field::x
          firstFragment: #F2
          type: dynamic
          getter: <testLibrary>::@class::C::@getter::x
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F4
          formalParameters
            #E0 optionalPositional hasDefaultValue hasImplicitType isFinal this.x
              firstFragment: #F5
              type: dynamic
              constantInitializer2: expression_0
              constantInitializer: expression_1
              field: <testLibrary>::@class::C::@field::x
      getters
        isOriginVariable x
          reference: <testLibrary>::@class::C::@getter::x
          firstFragment: #F3
          returnType: dynamic
          variable: <testLibrary>::@class::C::@field::x
''');
  }

  test_const_parameterDefaultValue_normal() async {
    var library = await buildLibrary(r'''
class C {
  const C.positional([p = 1 + 2]);
  const C.named({p: 1 + 2});
  void methodPositional([p = 1 + 2]) {}
  void methodPositionalWithoutDefault([p]) {}
  void methodNamed({p: 1 + 2}) {}
  void methodNamedWithoutDefault({p}) {}
}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          constructors
            #F2 isConst isOriginDeclaration positional (nameOffset:20) (firstTokenOffset:12) (offset:20)
              element: <testLibrary>::@class::C::@constructor::positional
              typeName: C
              typeNameOffset: 18
              periodOffset: 19
              formalParameters
                #F3 optionalPositional hasImplicitType isOriginDeclaration p (nameOffset:32) (firstTokenOffset:32) (offset:32)
                  element: <testLibrary>::@class::C::@constructor::positional::@formalParameter::p
                  constantInitializer2: expression_0
                    BinaryOperatorInvocation
                      leftOperand: IntegerLiteral
                        literal: 1 @36
                        staticType: int
                      operator: + @38
                      rightOperand: IntegerLiteral
                        literal: 2 @40
                        staticType: int
                      binaryOperator: add
                      element: dart:core::@class::num::@method::+
                      staticType: int
                  constantInitializer: expression_1
                    BinaryExpression
                      leftOperand: IntegerLiteral
                        literal: 1 @36
                        staticType: int
                      operator: + @38
                      rightOperand: IntegerLiteral
                        literal: 2 @40
                        staticType: int
                      element: dart:core::@class::num::@method::+
                      staticInvokeType: num Function(num)
                      staticType: int
            #F4 isConst isOriginDeclaration named (nameOffset:55) (firstTokenOffset:47) (offset:55)
              element: <testLibrary>::@class::C::@constructor::named
              typeName: C
              typeNameOffset: 53
              periodOffset: 54
              formalParameters
                #F5 optionalNamed hasImplicitType isOriginDeclaration p (nameOffset:62) (firstTokenOffset:62) (offset:62)
                  element: <testLibrary>::@class::C::@constructor::named::@formalParameter::p
                  constantInitializer2: expression_2
                    BinaryOperatorInvocation
                      leftOperand: IntegerLiteral
                        literal: 1 @65
                        staticType: int
                      operator: + @67
                      rightOperand: IntegerLiteral
                        literal: 2 @69
                        staticType: int
                      binaryOperator: add
                      element: dart:core::@class::num::@method::+
                      staticType: int
                  constantInitializer: expression_3
                    BinaryExpression
                      leftOperand: IntegerLiteral
                        literal: 1 @65
                        staticType: int
                      operator: + @67
                      rightOperand: IntegerLiteral
                        literal: 2 @69
                        staticType: int
                      element: dart:core::@class::num::@method::+
                      staticInvokeType: num Function(num)
                      staticType: int
          methods
            #F6 isComplete isOriginDeclaration methodPositional (nameOffset:81) (firstTokenOffset:76) (offset:81)
              element: <testLibrary>::@class::C::@method::methodPositional
              formalParameters
                #F7 optionalPositional hasImplicitType isOriginDeclaration p (nameOffset:99) (firstTokenOffset:99) (offset:99)
                  element: <testLibrary>::@class::C::@method::methodPositional::@formalParameter::p
                  constantInitializer2: expression_4
                    BinaryOperatorInvocation
                      leftOperand: IntegerLiteral
                        literal: 1 @103
                        staticType: int
                      operator: + @105
                      rightOperand: IntegerLiteral
                        literal: 2 @107
                        staticType: int
                      binaryOperator: add
                      element: dart:core::@class::num::@method::+
                      staticType: int
                  constantInitializer: expression_5
                    BinaryExpression
                      leftOperand: IntegerLiteral
                        literal: 1 @103
                        staticType: int
                      operator: + @105
                      rightOperand: IntegerLiteral
                        literal: 2 @107
                        staticType: int
                      element: dart:core::@class::num::@method::+
                      staticInvokeType: num Function(num)
                      staticType: int
            #F8 isComplete isOriginDeclaration methodPositionalWithoutDefault (nameOffset:121) (firstTokenOffset:116) (offset:121)
              element: <testLibrary>::@class::C::@method::methodPositionalWithoutDefault
              formalParameters
                #F9 optionalPositional hasImplicitType isOriginDeclaration p (nameOffset:153) (firstTokenOffset:153) (offset:153)
                  element: <testLibrary>::@class::C::@method::methodPositionalWithoutDefault::@formalParameter::p
            #F10 isComplete isOriginDeclaration methodNamed (nameOffset:167) (firstTokenOffset:162) (offset:167)
              element: <testLibrary>::@class::C::@method::methodNamed
              formalParameters
                #F11 optionalNamed hasImplicitType isOriginDeclaration p (nameOffset:180) (firstTokenOffset:180) (offset:180)
                  element: <testLibrary>::@class::C::@method::methodNamed::@formalParameter::p
                  constantInitializer2: expression_6
                    BinaryOperatorInvocation
                      leftOperand: IntegerLiteral
                        literal: 1 @183
                        staticType: int
                      operator: + @185
                      rightOperand: IntegerLiteral
                        literal: 2 @187
                        staticType: int
                      binaryOperator: add
                      element: dart:core::@class::num::@method::+
                      staticType: int
                  constantInitializer: expression_7
                    BinaryExpression
                      leftOperand: IntegerLiteral
                        literal: 1 @183
                        staticType: int
                      operator: + @185
                      rightOperand: IntegerLiteral
                        literal: 2 @187
                        staticType: int
                      element: dart:core::@class::num::@method::+
                      staticInvokeType: num Function(num)
                      staticType: int
            #F12 isComplete isOriginDeclaration methodNamedWithoutDefault (nameOffset:201) (firstTokenOffset:196) (offset:201)
              element: <testLibrary>::@class::C::@method::methodNamedWithoutDefault
              formalParameters
                #F13 optionalNamed hasImplicitType isOriginDeclaration p (nameOffset:228) (firstTokenOffset:228) (offset:228)
                  element: <testLibrary>::@class::C::@method::methodNamedWithoutDefault::@formalParameter::p
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      constructors
        isConst isOriginDeclaration positional
          reference: <testLibrary>::@class::C::@constructor::positional
          firstFragment: #F2
          formalParameters
            #E0 optionalPositional hasDefaultValue hasImplicitType p
              firstFragment: #F3
              type: dynamic
              constantInitializer2: expression_0
              constantInitializer: expression_1
        isConst isOriginDeclaration named
          reference: <testLibrary>::@class::C::@constructor::named
          firstFragment: #F4
          formalParameters
            #E1 optionalNamed hasDefaultValue hasImplicitType p
              firstFragment: #F5
              type: dynamic
              constantInitializer2: expression_2
              constantInitializer: expression_3
      methods
        isOriginDeclaration methodPositional
          reference: <testLibrary>::@class::C::@method::methodPositional
          firstFragment: #F6
          formalParameters
            #E2 optionalPositional hasDefaultValue hasImplicitType p
              firstFragment: #F7
              type: dynamic
              constantInitializer2: expression_4
              constantInitializer: expression_5
          returnType: void
        isOriginDeclaration methodPositionalWithoutDefault
          reference: <testLibrary>::@class::C::@method::methodPositionalWithoutDefault
          firstFragment: #F8
          formalParameters
            #E3 optionalPositional hasImplicitType p
              firstFragment: #F9
              type: dynamic
          returnType: void
        isOriginDeclaration methodNamed
          reference: <testLibrary>::@class::C::@method::methodNamed
          firstFragment: #F10
          formalParameters
            #E4 optionalNamed hasDefaultValue hasImplicitType p
              firstFragment: #F11
              type: dynamic
              constantInitializer2: expression_6
              constantInitializer: expression_7
          returnType: void
        isOriginDeclaration methodNamedWithoutDefault
          reference: <testLibrary>::@class::C::@method::methodNamedWithoutDefault
          firstFragment: #F12
          formalParameters
            #E5 optionalNamed hasImplicitType p
              firstFragment: #F13
              type: dynamic
          returnType: void
''');
  }

  test_const_postfixExpression_increment() async {
    var library = await buildLibrary(r'''
const a = 0;
const b = a++;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            IntegerLiteral
              literal: 0 @10
              staticType: int
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:19) (firstTokenOffset:19) (offset:19)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_1
            IncrementOrDecrementExpression
              target: UnqualifiedNameAssignmentTarget
                name: a @23
                read: GetterInvocationResolution
                  element: <testLibrary>::@getter::a
                  type: int
                write: InvalidNamedWriteResolution
                  recoveryElement: <testLibrary>::@getter::a
              operator: ++ @24
              operation: increment
              position: postfix
              element: dart:core::@class::num::@method::+
              operatorResultType: int
              staticType: int
          constantInitializer: expression_2
            PostfixExpression
              operand: SimpleIdentifier
                token: a @23
                element: <null>
                staticType: null
              operator: ++ @24
              readElement: <testLibrary>::@getter::a
              readType: int
              writeElement: <testLibrary>::@getter::a
              writeType: InvalidType
              element: dart:core::@class::num::@method::+
              staticType: int
          inducedGetter: #F4
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:19)
          element: <testLibrary>::@getter::b
          inducingVariable: #F3
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F3
      type: int
      constantInitializer2: expression_1
      constantInitializer: expression_2
      getter: <testLibrary>::@getter::b
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::a
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F4
      returnType: int
      variable: <testLibrary>::@topLevelVariable::b
''');
  }

  test_const_postfixExpression_increment_invalidTarget() async {
    var library = await buildLibrary(r'''
const a = ((0)++);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            ParenthesizedExpression
              leftParenthesis: ( @10
              expression2: IncrementOrDecrementExpression
                target: InvalidExpressionAssignmentTarget
                  expression: ParenthesizedExpression
                    leftParenthesis: ( @11
                    expression2: IntegerLiteral
                      literal: 0 @12
                      staticType: int
                    rightParenthesis: ) @13
                    staticType: int
                  read: InvalidReadResolution
                  write: InvalidWriteResolution
                operator: ++ @14
                operation: increment
                position: postfix
                element: <null>
                operatorResultType: InvalidType
                staticType: InvalidType
              expression(v1): PostfixExpression
                operand: ParenthesizedExpression
                  leftParenthesis: ( @11
                  expression: IntegerLiteral
                    literal: 0 @12
                    staticType: int
                  rightParenthesis: ) @13
                  staticType: int
                operator: ++ @14
                readElement: <null>
                readType: InvalidType
                writeElement: <null>
                writeType: InvalidType
                element: <null>
                staticType: InvalidType
              rightParenthesis: ) @16
              staticType: InvalidType
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: InvalidType
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  test_const_prefixExpression_class_unaryMinus() async {
    var library = await buildLibrary(r'''
const a = 0;
const b = -a;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            IntegerLiteral
              literal: 0 @10
              staticType: int
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:19) (firstTokenOffset:19) (offset:19)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_1
            UnaryOperatorInvocation
              operator: - @23
              operand: UnqualifiedNameExpression
                name: a @24
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@getter::a
                  type: int
                staticType: int
              unaryOperator: negate
              element: dart:core::@class::int::@method::unary-
              staticType: int
          constantInitializer: expression_2
            PrefixExpression
              operator: - @23
              operand: SimpleIdentifier
                token: a @24
                element: <testLibrary>::@getter::a
                staticType: int
              element: dart:core::@class::int::@method::unary-
              staticType: int
          inducedGetter: #F4
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:19)
          element: <testLibrary>::@getter::b
          inducingVariable: #F3
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F3
      type: int
      constantInitializer2: expression_1
      constantInitializer: expression_2
      getter: <testLibrary>::@getter::b
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::a
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F4
      returnType: int
      variable: <testLibrary>::@topLevelVariable::b
''');
  }

  test_const_prefixExpression_extension_unaryMinus() async {
    newFile('$testPackageLibPath/a.dart', r'''
extension E on Object {
  int operator -() => 0;
}
const a = const Object();
''');
    var library = await buildLibrary(r'''
import 'a.dart';

const b = -a;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:24) (firstTokenOffset:24) (offset:24)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_0
            UnaryOperatorInvocation
              operator: - @28
              operand: UnqualifiedNameExpression
                name: a @29
                resolution: GetterInvocationResolution
                  element: package:test/a.dart::@getter::a
                  type: Object
                staticType: Object
              unaryOperator: negate
              element: package:test/a.dart::@extension::E::@method::unary-
              staticType: int
          constantInitializer: expression_1
            PrefixExpression
              operator: - @28
              operand: SimpleIdentifier
                token: a @29
                element: package:test/a.dart::@getter::a
                staticType: Object
              element: package:test/a.dart::@extension::E::@method::unary-
              staticType: int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:24)
          element: <testLibrary>::@getter::b
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::b
  getters
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::b
''');
  }

  test_const_prefixExpression_increment() async {
    var library = await buildLibrary(r'''
const a = 0;
const b = ++a;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            IntegerLiteral
              literal: 0 @10
              staticType: int
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:19) (firstTokenOffset:19) (offset:19)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_1
            IncrementOrDecrementExpression
              operator: ++ @23
              target: UnqualifiedNameAssignmentTarget
                name: a @25
                read: GetterInvocationResolution
                  element: <testLibrary>::@getter::a
                  type: int
                write: InvalidNamedWriteResolution
                  recoveryElement: <testLibrary>::@getter::a
              operation: increment
              position: prefix
              element: dart:core::@class::num::@method::+
              operatorResultType: int
              staticType: int
          constantInitializer: expression_2
            PrefixExpression
              operator: ++ @23
              operand: SimpleIdentifier
                token: a @25
                element: <null>
                staticType: null
              readElement: <testLibrary>::@getter::a
              readType: int
              writeElement: <testLibrary>::@getter::a
              writeType: InvalidType
              element: dart:core::@class::num::@method::+
              staticType: int
          inducedGetter: #F4
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:19)
          element: <testLibrary>::@getter::b
          inducingVariable: #F3
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F3
      type: int
      constantInitializer2: expression_1
      constantInitializer: expression_2
      getter: <testLibrary>::@getter::b
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::a
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F4
      returnType: int
      variable: <testLibrary>::@topLevelVariable::b
''');
  }

  test_const_prefixExpression_increment_invalidTarget() async {
    var library = await buildLibrary(r'''
const a = (++(0));
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            ParenthesizedExpression
              leftParenthesis: ( @10
              expression2: IncrementOrDecrementExpression
                operator: ++ @11
                target: InvalidExpressionAssignmentTarget
                  expression: ParenthesizedExpression
                    leftParenthesis: ( @13
                    expression2: IntegerLiteral
                      literal: 0 @14
                      staticType: int
                    rightParenthesis: ) @15
                    staticType: int
                  read: InvalidReadResolution
                  write: InvalidWriteResolution
                operation: increment
                position: prefix
                element: <null>
                operatorResultType: InvalidType
                staticType: InvalidType
              expression(v1): PrefixExpression
                operator: ++ @11
                operand: ParenthesizedExpression
                  leftParenthesis: ( @13
                  expression: IntegerLiteral
                    literal: 0 @14
                    staticType: int
                  rightParenthesis: ) @15
                  staticType: int
                readElement: <null>
                readType: InvalidType
                writeElement: <null>
                writeType: InvalidType
                element: <null>
                staticType: InvalidType
              rightParenthesis: ) @16
              staticType: InvalidType
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: InvalidType
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::a
''');
  }

  void test_const_recordLiteral() async {
    var library = await buildLibrary(r'''
const a = 0;
const b = (a, a: a);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            IntegerLiteral
              literal: 0 @10
              staticType: int
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:19) (firstTokenOffset:19) (offset:19)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_1
            RecordLiteral
              leftParenthesis: ( @23
              fields2
                UnqualifiedNameExpression
                  name: a @24
                  resolution: GetterInvocationResolution
                    element: <testLibrary>::@getter::a
                    type: int
                  staticType: int
                RecordLiteralNamedField
                  name: a @27
                  colon: : @28
                  fieldExpression2: UnqualifiedNameExpression
                    name: a @30
                    resolution: GetterInvocationResolution
                      element: <testLibrary>::@getter::a
                      type: int
                    staticType: int
                  fieldExpression(v1): SimpleIdentifier
                    token: a @30
                    element: <testLibrary>::@getter::a
                    staticType: int
              fields(v1)
                SimpleIdentifier
                  token: a @24
                  element: <testLibrary>::@getter::a
                  staticType: int
                RecordLiteralNamedField
                  name: a @27
                  colon: : @28
                  fieldExpression: SimpleIdentifier
                    token: a @30
                    element: <testLibrary>::@getter::a
                    staticType: int
              rightParenthesis: ) @31
              staticType: (int, {int a})
          inducedGetter: #F4
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:19)
          element: <testLibrary>::@getter::b
          inducingVariable: #F3
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F3
      type: (int, {int a})
      constantInitializer2: expression_1
      getter: <testLibrary>::@getter::b
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::a
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F4
      returnType: (int, {int a})
      variable: <testLibrary>::@topLevelVariable::b
''');
  }

  void test_const_recordLiteral_explicitConst() async {
    var library = await buildLibrary(r'''
const a = 0;
const b = const (a, a: a);
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            IntegerLiteral
              literal: 0 @10
              staticType: int
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:19) (firstTokenOffset:19) (offset:19)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_1
            RecordLiteral
              constKeyword: const @23
              leftParenthesis: ( @29
              fields2
                UnqualifiedNameExpression
                  name: a @30
                  resolution: GetterInvocationResolution
                    element: <testLibrary>::@getter::a
                    type: int
                  staticType: int
                RecordLiteralNamedField
                  name: a @33
                  colon: : @34
                  fieldExpression2: UnqualifiedNameExpression
                    name: a @36
                    resolution: GetterInvocationResolution
                      element: <testLibrary>::@getter::a
                      type: int
                    staticType: int
                  fieldExpression(v1): SimpleIdentifier
                    token: a @36
                    element: <testLibrary>::@getter::a
                    staticType: int
              fields(v1)
                SimpleIdentifier
                  token: a @30
                  element: <testLibrary>::@getter::a
                  staticType: int
                RecordLiteralNamedField
                  name: a @33
                  colon: : @34
                  fieldExpression: SimpleIdentifier
                    token: a @36
                    element: <testLibrary>::@getter::a
                    staticType: int
              rightParenthesis: ) @37
              staticType: (int, {int a})
          inducedGetter: #F4
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:19)
          element: <testLibrary>::@getter::b
          inducingVariable: #F3
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F3
      type: (int, {int a})
      constantInitializer2: expression_1
      getter: <testLibrary>::@getter::b
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::a
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F4
      returnType: (int, {int a})
      variable: <testLibrary>::@topLevelVariable::b
''');
  }

  test_const_reference_staticField() async {
    var library = await buildLibrary(r'''
class C {
  static const int F = 42;
}

const V = C.F;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          fields
            #F2 hasInitializer isConst isOriginDeclaration isStatic F (nameOffset:29) (firstTokenOffset:29) (offset:29)
              element: <testLibrary>::@class::C::@field::F
              constantInitializer2: expression_0
                IntegerLiteral
                  literal: 42 @33
                  staticType: int
              inducedGetter: #F3
          constructors
            #F4 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
          getters
            #F3 isComplete isOriginVariable isStatic F (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
              element: <testLibrary>::@class::C::@getter::F
              inducingVariable: #F2
      topLevelVariables
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:46) (firstTokenOffset:46) (offset:46)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_1
            ReceiverPropertyExtraction
              receiver: StaticQualifier
                name: C @50
                element: <testLibrary>::@class::C
              operator: . @51
              name: F @52
              resolution: GetterInvocationResolution
                element: <testLibrary>::@class::C::@getter::F
                type: int
              staticType: int
          constantInitializer: expression_2
            PrefixedIdentifier
              prefix: SimpleIdentifier
                token: C @50
                element: <testLibrary>::@class::C
                staticType: null
              period: . @51
              identifier: SimpleIdentifier
                token: F @52
                element: <testLibrary>::@class::C::@getter::F
                staticType: int
              element: <testLibrary>::@class::C::@getter::F
              staticType: int
          inducedGetter: #F6
      getters
        #F6 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:46)
          element: <testLibrary>::@getter::V
          inducingVariable: #F5
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      fields
        hasInitializer isConst isOriginDeclaration isStatic F
          reference: <testLibrary>::@class::C::@field::F
          firstFragment: #F2
          type: int
          constantInitializer2: expression_0
          getter: <testLibrary>::@class::C::@getter::F
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F4
      getters
        isOriginVariable isStatic F
          reference: <testLibrary>::@class::C::@getter::F
          firstFragment: #F3
          returnType: int
          variable: <testLibrary>::@class::C::@field::F
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F5
      type: int
      constantInitializer2: expression_1
      constantInitializer: expression_2
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F6
      returnType: int
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_reference_staticField_imported() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {
  static const int F = 42;
}
''');
    var library = await buildLibrary(r'''
import 'a.dart';

const V = C.F;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:24) (firstTokenOffset:24) (offset:24)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            ReceiverPropertyExtraction
              receiver: StaticQualifier
                name: C @28
                element: package:test/a.dart::@class::C
              operator: . @29
              name: F @30
              resolution: GetterInvocationResolution
                element: package:test/a.dart::@class::C::@getter::F
                type: int
              staticType: int
          constantInitializer: expression_1
            PrefixedIdentifier
              prefix: SimpleIdentifier
                token: C @28
                element: package:test/a.dart::@class::C
                staticType: null
              period: . @29
              identifier: SimpleIdentifier
                token: F @30
                element: package:test/a.dart::@class::C::@getter::F
                staticType: int
              element: package:test/a.dart::@class::C::@getter::F
              staticType: int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:24)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_reference_staticField_imported_withPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {
  static const int F = 42;
}
''');
    var library = await buildLibrary(r'''
import 'a.dart' as p;

const V = p.C.F;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart as p (nameOffset:19) (firstTokenOffset:<null>) (offset:19)
      prefixes
        <testLibraryFragment>::@prefix::p
          fragments: @19
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:29) (firstTokenOffset:29) (offset:29)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            ReceiverPropertyExtraction
              receiver: StaticQualifier
                importPrefix: ImportPrefixReference
                  name: p @33
                  period: . @34
                  element: <testLibraryFragment>::@prefix::p
                name: C @35
                element: package:test/a.dart::@class::C
              operator: . @36
              name: F @37
              resolution: GetterInvocationResolution
                element: package:test/a.dart::@class::C::@getter::F
                type: int
              staticType: int
          constantInitializer: expression_1
            PropertyAccess
              target: PrefixedIdentifier
                prefix: SimpleIdentifier
                  token: p @33
                  element: <testLibraryFragment>::@prefix::p
                  staticType: null
                period: . @34
                identifier: SimpleIdentifier
                  token: C @35
                  element: package:test/a.dart::@class::C
                  staticType: null
                element: package:test/a.dart::@class::C
                staticType: null
              operator: . @36
              propertyName: SimpleIdentifier
                token: F @37
                element: package:test/a.dart::@class::C::@getter::F
                staticType: int
              staticType: int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_reference_staticField_typeAlias() async {
    var library = await buildLibrary(r'''
class C {
  static const int F = 42;
}

typedef A = C;

const V = A.F;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          fields
            #F2 hasInitializer isConst isOriginDeclaration isStatic F (nameOffset:29) (firstTokenOffset:29) (offset:29)
              element: <testLibrary>::@class::C::@field::F
              constantInitializer2: expression_0
                IntegerLiteral
                  literal: 42 @33
                  staticType: int
              inducedGetter: #F3
          constructors
            #F4 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
          getters
            #F3 isComplete isOriginVariable isStatic F (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
              element: <testLibrary>::@class::C::@getter::F
              inducingVariable: #F2
      typeAliases
        #F5 A (nameOffset:48) (firstTokenOffset:40) (offset:48)
          element: <testLibrary>::@typeAlias::A
      topLevelVariables
        #F6 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:62) (firstTokenOffset:62) (offset:62)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_1
            ReceiverPropertyExtraction
              receiver: StaticQualifier
                name: A @66
                element: <testLibrary>::@typeAlias::A
              operator: . @67
              name: F @68
              resolution: GetterInvocationResolution
                element: <testLibrary>::@class::C::@getter::F
                type: int
              staticType: int
          constantInitializer: expression_2
            PrefixedIdentifier
              prefix: SimpleIdentifier
                token: A @66
                element: <testLibrary>::@typeAlias::A
                staticType: null
              period: . @67
              identifier: SimpleIdentifier
                token: F @68
                element: <testLibrary>::@class::C::@getter::F
                staticType: int
              element: <testLibrary>::@class::C::@getter::F
              staticType: int
          inducedGetter: #F7
      getters
        #F7 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:62)
          element: <testLibrary>::@getter::V
          inducingVariable: #F6
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      fields
        hasInitializer isConst isOriginDeclaration isStatic F
          reference: <testLibrary>::@class::C::@field::F
          firstFragment: #F2
          type: int
          constantInitializer2: expression_0
          getter: <testLibrary>::@class::C::@getter::F
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F4
      getters
        isOriginVariable isStatic F
          reference: <testLibrary>::@class::C::@getter::F
          firstFragment: #F3
          returnType: int
          variable: <testLibrary>::@class::C::@field::F
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F5
      aliasedType: C
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F6
      type: int
      constantInitializer2: expression_1
      constantInitializer: expression_2
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F7
      returnType: int
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_reference_staticMethod() async {
    var library = await buildLibrary(r'''
class C {
  static int m(int a, String b) => 42;
}

const V = C.m;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          constructors
            #F2 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
          methods
            #F3 isComplete isOriginDeclaration isStatic m (nameOffset:23) (firstTokenOffset:12) (offset:23)
              element: <testLibrary>::@class::C::@method::m
              formalParameters
                #F4 requiredPositional isOriginDeclaration a (nameOffset:29) (firstTokenOffset:25) (offset:29)
                  element: <testLibrary>::@class::C::@method::m::@formalParameter::a
                #F5 requiredPositional isOriginDeclaration b (nameOffset:39) (firstTokenOffset:32) (offset:39)
                  element: <testLibrary>::@class::C::@method::m::@formalParameter::b
      topLevelVariables
        #F6 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:58) (firstTokenOffset:58) (offset:58)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            ReceiverPropertyExtraction
              receiver: StaticQualifier
                name: C @62
                element: <testLibrary>::@class::C
              operator: . @63
              name: m @64
              resolution: ExecutableTearOffResolution
                element: <testLibrary>::@class::C::@method::m
                type: int Function(int, String)
              staticType: int Function(int, String)
          constantInitializer: expression_1
            PrefixedIdentifier
              prefix: SimpleIdentifier
                token: C @62
                element: <testLibrary>::@class::C
                staticType: null
              period: . @63
              identifier: SimpleIdentifier
                token: m @64
                element: <testLibrary>::@class::C::@method::m
                staticType: int Function(int, String)
              element: <testLibrary>::@class::C::@method::m
              staticType: int Function(int, String)
          inducedGetter: #F7
      getters
        #F7 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:58)
          element: <testLibrary>::@getter::V
          inducingVariable: #F6
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F2
      methods
        isOriginDeclaration isStatic m
          reference: <testLibrary>::@class::C::@method::m
          firstFragment: #F3
          formalParameters
            #E0 requiredPositional a
              firstFragment: #F4
              type: int
            #E1 requiredPositional b
              firstFragment: #F5
              type: String
          returnType: int
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F6
      type: int Function(int, String)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F7
      returnType: int Function(int, String)
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_reference_staticMethod_imported() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {
  static int m(int a, String b) => 42;
}
''');
    var library = await buildLibrary(r'''
import 'a.dart';

const V = C.m;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:24) (firstTokenOffset:24) (offset:24)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            ReceiverPropertyExtraction
              receiver: StaticQualifier
                name: C @28
                element: package:test/a.dart::@class::C
              operator: . @29
              name: m @30
              resolution: ExecutableTearOffResolution
                element: package:test/a.dart::@class::C::@method::m
                type: int Function(int, String)
              staticType: int Function(int, String)
          constantInitializer: expression_1
            PrefixedIdentifier
              prefix: SimpleIdentifier
                token: C @28
                element: package:test/a.dart::@class::C
                staticType: null
              period: . @29
              identifier: SimpleIdentifier
                token: m @30
                element: package:test/a.dart::@class::C::@method::m
                staticType: int Function(int, String)
              element: package:test/a.dart::@class::C::@method::m
              staticType: int Function(int, String)
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:24)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: int Function(int, String)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: int Function(int, String)
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_reference_staticMethod_imported_withPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {
  static int m(int a, String b) => 42;
}
''');
    var library = await buildLibrary(r'''
import 'a.dart' as p;

const V = p.C.m;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart as p (nameOffset:19) (firstTokenOffset:<null>) (offset:19)
      prefixes
        <testLibraryFragment>::@prefix::p
          fragments: @19
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:29) (firstTokenOffset:29) (offset:29)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            ReceiverPropertyExtraction
              receiver: StaticQualifier
                importPrefix: ImportPrefixReference
                  name: p @33
                  period: . @34
                  element: <testLibraryFragment>::@prefix::p
                name: C @35
                element: package:test/a.dart::@class::C
              operator: . @36
              name: m @37
              resolution: ExecutableTearOffResolution
                element: package:test/a.dart::@class::C::@method::m
                type: int Function(int, String)
              staticType: int Function(int, String)
          constantInitializer: expression_1
            PropertyAccess
              target: PrefixedIdentifier
                prefix: SimpleIdentifier
                  token: p @33
                  element: <testLibraryFragment>::@prefix::p
                  staticType: null
                period: . @34
                identifier: SimpleIdentifier
                  token: C @35
                  element: package:test/a.dart::@class::C
                  staticType: null
                element: package:test/a.dart::@class::C
                staticType: null
              operator: . @36
              propertyName: SimpleIdentifier
                token: m @37
                element: package:test/a.dart::@class::C::@method::m
                staticType: int Function(int, String)
              staticType: int Function(int, String)
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: int Function(int, String)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: int Function(int, String)
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_reference_staticMethod_ofExtension() async {
    var library = await buildLibrary(r'''
class A {}

extension E on A {
  static void f() {}
}

const x = E.f;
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
          methods
            #F4 isComplete isOriginDeclaration isStatic f (nameOffset:45) (firstTokenOffset:33) (offset:45)
              element: <testLibrary>::@extension::E::@method::f
      topLevelVariables
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:61) (firstTokenOffset:61) (offset:61)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            ReceiverPropertyExtraction
              receiver: StaticQualifier
                name: E @65
                element: <testLibrary>::@extension::E
              operator: . @66
              name: f @67
              resolution: ExecutableTearOffResolution
                element: <testLibrary>::@extension::E::@method::f
                type: void Function()
              staticType: void Function()
          constantInitializer: expression_1
            PrefixedIdentifier
              prefix: SimpleIdentifier
                token: E @65
                element: <testLibrary>::@extension::E
                staticType: null
              period: . @66
              identifier: SimpleIdentifier
                token: f @67
                element: <testLibrary>::@extension::E::@method::f
                staticType: void Function()
              element: <testLibrary>::@extension::E::@method::f
              staticType: void Function()
          inducedGetter: #F6
      getters
        #F6 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:61)
          element: <testLibrary>::@getter::x
          inducingVariable: #F5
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
      methods
        isOriginDeclaration isStatic f
          reference: <testLibrary>::@extension::E::@method::f
          firstFragment: #F4
          returnType: void
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F5
      type: void Function()
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F6
      returnType: void Function()
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_reference_topLevelFunction() async {
    var library = await buildLibrary(r'''
foo() {}
const V = foo;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:15) (firstTokenOffset:15) (offset:15)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            UnqualifiedNameExpression
              name: foo @19
              resolution: ExecutableTearOffResolution
                element: <testLibrary>::@function::foo
                type: dynamic Function()
              staticType: dynamic Function()
          constantInitializer: expression_1
            SimpleIdentifier
              token: foo @19
              element: <testLibrary>::@function::foo
              staticType: dynamic Function()
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:15)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
      functions
        #F3 hasImplicitReturnType isComplete isOriginDeclaration isStatic foo (nameOffset:0) (firstTokenOffset:0) (offset:0)
          element: <testLibrary>::@function::foo
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: dynamic Function()
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: dynamic Function()
      variable: <testLibrary>::@topLevelVariable::V
  functions
    hasImplicitReturnType isOriginDeclaration isStatic foo
      reference: <testLibrary>::@function::foo
      firstFragment: #F3
      returnType: dynamic
''');
  }

  test_const_reference_topLevelFunction_generic() async {
    var library = await buildLibrary(r'''
R foo<P, R>(P p) {}
const V = foo;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:26) (firstTokenOffset:26) (offset:26)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            UnqualifiedNameExpression
              name: foo @30
              resolution: ExecutableTearOffResolution
                element: <testLibrary>::@function::foo
                type: R Function<P, R>(P)
              staticType: R Function<P, R>(P)
          constantInitializer: expression_1
            SimpleIdentifier
              token: foo @30
              element: <testLibrary>::@function::foo
              staticType: R Function<P, R>(P)
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:26)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
      functions
        #F3 isComplete isOriginDeclaration isStatic foo (nameOffset:2) (firstTokenOffset:0) (offset:2)
          element: <testLibrary>::@function::foo
          typeParameters
            #F4 P (nameOffset:6) (firstTokenOffset:6) (offset:6)
              element: #E0 P
            #F5 R (nameOffset:9) (firstTokenOffset:9) (offset:9)
              element: #E1 R
          formalParameters
            #F6 requiredPositional isOriginDeclaration p (nameOffset:14) (firstTokenOffset:12) (offset:14)
              element: <testLibrary>::@function::foo::@formalParameter::p
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: R Function<P, R>(P)
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: R Function<P, R>(P)
      variable: <testLibrary>::@topLevelVariable::V
  functions
    isOriginDeclaration isStatic foo
      reference: <testLibrary>::@function::foo
      firstFragment: #F3
      typeParameters
        #E0 P
          firstFragment: #F4
        #E1 R
          firstFragment: #F5
      formalParameters
        #E2 requiredPositional p
          firstFragment: #F6
          type: P
      returnType: R
''');
  }

  test_const_reference_topLevelFunction_imported() async {
    newFile('$testPackageLibPath/a.dart', r'''
foo() {}
''');
    var library = await buildLibrary(r'''
import 'a.dart';

const V = foo;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:24) (firstTokenOffset:24) (offset:24)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            UnqualifiedNameExpression
              name: foo @28
              resolution: ExecutableTearOffResolution
                element: package:test/a.dart::@function::foo
                type: dynamic Function()
              staticType: dynamic Function()
          constantInitializer: expression_1
            SimpleIdentifier
              token: foo @28
              element: package:test/a.dart::@function::foo
              staticType: dynamic Function()
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:24)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: dynamic Function()
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: dynamic Function()
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_reference_topLevelFunction_imported_withPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
foo() {}
''');
    var library = await buildLibrary(r'''
import 'a.dart' as p;

const V = p.foo;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart as p (nameOffset:19) (firstTokenOffset:<null>) (offset:19)
      prefixes
        <testLibraryFragment>::@prefix::p
          fragments: @19
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:29) (firstTokenOffset:29) (offset:29)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            ImportPrefixedNameExpression
              importPrefix: ImportPrefixReference
                name: p @33
                period: . @34
                element: <testLibraryFragment>::@prefix::p
              name: foo @35
              resolution: ExecutableTearOffResolution
                element: package:test/a.dart::@function::foo
                type: dynamic Function()
              staticType: dynamic Function()
          constantInitializer: expression_1
            PrefixedIdentifier
              prefix: SimpleIdentifier
                token: p @33
                element: <testLibraryFragment>::@prefix::p
                staticType: null
              period: . @34
              identifier: SimpleIdentifier
                token: foo @35
                element: package:test/a.dart::@function::foo
                staticType: dynamic Function()
              element: package:test/a.dart::@function::foo
              staticType: dynamic Function()
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: dynamic Function()
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: dynamic Function()
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_reference_topLevelVariable() async {
    var library = await buildLibrary(r'''
const A = 1;
const B = A + 2;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic A (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::A
          constantInitializer2: expression_0
            IntegerLiteral
              literal: 1 @10
              staticType: int
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic B (nameOffset:19) (firstTokenOffset:19) (offset:19)
          element: <testLibrary>::@topLevelVariable::B
          constantInitializer2: expression_1
            BinaryOperatorInvocation
              leftOperand: UnqualifiedNameExpression
                name: A @23
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@getter::A
                  type: int
                staticType: int
              operator: + @25
              rightOperand: IntegerLiteral
                literal: 2 @27
                staticType: int
              binaryOperator: add
              element: dart:core::@class::num::@method::+
              staticType: int
          constantInitializer: expression_2
            BinaryExpression
              leftOperand: SimpleIdentifier
                token: A @23
                element: <testLibrary>::@getter::A
                staticType: int
              operator: + @25
              rightOperand: IntegerLiteral
                literal: 2 @27
                staticType: int
              element: dart:core::@class::num::@method::+
              staticInvokeType: num Function(num)
              staticType: int
          inducedGetter: #F4
      getters
        #F2 isComplete isOriginVariable isStatic A (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::A
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic B (nameOffset:<null>) (firstTokenOffset:<null>) (offset:19)
          element: <testLibrary>::@getter::B
          inducingVariable: #F3
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer A
      reference: <testLibrary>::@topLevelVariable::A
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::A
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer B
      reference: <testLibrary>::@topLevelVariable::B
      firstFragment: #F3
      type: int
      constantInitializer2: expression_1
      constantInitializer: expression_2
      getter: <testLibrary>::@getter::B
  getters
    isOriginVariable isStatic A
      reference: <testLibrary>::@getter::A
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::A
    isOriginVariable isStatic B
      reference: <testLibrary>::@getter::B
      firstFragment: #F4
      returnType: int
      variable: <testLibrary>::@topLevelVariable::B
''');
  }

  test_const_reference_topLevelVariable_imported() async {
    newFile('$testPackageLibPath/a.dart', r'''
const A = 1;
''');
    var library = await buildLibrary(r'''
import 'a.dart';

const B = A + 2;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic B (nameOffset:24) (firstTokenOffset:24) (offset:24)
          element: <testLibrary>::@topLevelVariable::B
          constantInitializer2: expression_0
            BinaryOperatorInvocation
              leftOperand: UnqualifiedNameExpression
                name: A @28
                resolution: GetterInvocationResolution
                  element: package:test/a.dart::@getter::A
                  type: int
                staticType: int
              operator: + @30
              rightOperand: IntegerLiteral
                literal: 2 @32
                staticType: int
              binaryOperator: add
              element: dart:core::@class::num::@method::+
              staticType: int
          constantInitializer: expression_1
            BinaryExpression
              leftOperand: SimpleIdentifier
                token: A @28
                element: package:test/a.dart::@getter::A
                staticType: int
              operator: + @30
              rightOperand: IntegerLiteral
                literal: 2 @32
                staticType: int
              element: dart:core::@class::num::@method::+
              staticInvokeType: num Function(num)
              staticType: int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic B (nameOffset:<null>) (firstTokenOffset:<null>) (offset:24)
          element: <testLibrary>::@getter::B
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer B
      reference: <testLibrary>::@topLevelVariable::B
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::B
  getters
    isOriginVariable isStatic B
      reference: <testLibrary>::@getter::B
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::B
''');
  }

  test_const_reference_topLevelVariable_imported_withPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
const A = 1;
''');
    var library = await buildLibrary(r'''
import 'a.dart' as p;

const B = p.A + 2;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart as p (nameOffset:19) (firstTokenOffset:<null>) (offset:19)
      prefixes
        <testLibraryFragment>::@prefix::p
          fragments: @19
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic B (nameOffset:29) (firstTokenOffset:29) (offset:29)
          element: <testLibrary>::@topLevelVariable::B
          constantInitializer2: expression_0
            BinaryOperatorInvocation
              leftOperand: ImportPrefixedNameExpression
                importPrefix: ImportPrefixReference
                  name: p @33
                  period: . @34
                  element: <testLibraryFragment>::@prefix::p
                name: A @35
                resolution: GetterInvocationResolution
                  element: package:test/a.dart::@getter::A
                  type: int
                staticType: int
              operator: + @37
              rightOperand: IntegerLiteral
                literal: 2 @39
                staticType: int
              binaryOperator: add
              element: dart:core::@class::num::@method::+
              staticType: int
          constantInitializer: expression_1
            BinaryExpression
              leftOperand: PrefixedIdentifier
                prefix: SimpleIdentifier
                  token: p @33
                  element: <testLibraryFragment>::@prefix::p
                  staticType: null
                period: . @34
                identifier: SimpleIdentifier
                  token: A @35
                  element: package:test/a.dart::@getter::A
                  staticType: int
                element: package:test/a.dart::@getter::A
                staticType: int
              operator: + @37
              rightOperand: IntegerLiteral
                literal: 2 @39
                staticType: int
              element: dart:core::@class::num::@method::+
              staticInvokeType: num Function(num)
              staticType: int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic B (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
          element: <testLibrary>::@getter::B
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer B
      reference: <testLibrary>::@topLevelVariable::B
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::B
  getters
    isOriginVariable isStatic B
      reference: <testLibrary>::@getter::B
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::B
''');
  }

  test_const_reference_type() async {
    var library = await buildLibrary(r'''
class C {}

class D<T> {}

enum E { a, b, c }

typedef F = dynamic Function(int a, String b);
const vDynamic = dynamic;
const vNull = Null;
const vObject = Object;
const vClass = C;
const vGenericClass = D;
const vEnum = E;
const vFunctionTypeAlias = F;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          constructors
            #F2 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
        #F3 class D (nameOffset:18) (firstTokenOffset:12) (offset:18)
          element: <testLibrary>::@class::D
          typeParameters
            #F4 T (nameOffset:20) (firstTokenOffset:20) (offset:20)
              element: #E0 T
          constructors
            #F5 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:18)
              element: <testLibrary>::@class::D::@constructor::new
              typeName: D
      enums
        #F6 enum E (nameOffset:32) (firstTokenOffset:27) (offset:32)
          element: <testLibrary>::@enum::E
          fields
            #F7 hasImplicitType hasInitializer isConst isEnumConstant isOriginDeclaration isStatic a (nameOffset:36) (firstTokenOffset:36) (offset:36)
              element: <testLibrary>::@enum::E::@field::a
              constantInitializer2: expression_0
                TypeQualifiedConstructorInvocation
                  constructorReference: ConstructorReference2
                    qualifier: ConstructorQualifier
                      name: E @-1
                      element: <testLibrary>::@enum::E
                      type: E
                    element: <testLibrary>::@enum::E::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @0
                    rightParenthesis: ) @0
                  staticType: E
              constantInitializer: expression_1
                InstanceCreationExpression
                  constructorName: ConstructorName
                    type: NamedType
                      name: E @-1
                      element: <testLibrary>::@enum::E
                      type: E
                    element: <testLibrary>::@enum::E::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @0
                    rightParenthesis: ) @0
                  staticType: E
              inducedGetter: #F8
            #F9 hasImplicitType hasInitializer isConst isEnumConstant isOriginDeclaration isStatic b (nameOffset:39) (firstTokenOffset:39) (offset:39)
              element: <testLibrary>::@enum::E::@field::b
              constantInitializer2: expression_2
                TypeQualifiedConstructorInvocation
                  constructorReference: ConstructorReference2
                    qualifier: ConstructorQualifier
                      name: E @-1
                      element: <testLibrary>::@enum::E
                      type: E
                    element: <testLibrary>::@enum::E::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @0
                    rightParenthesis: ) @0
                  staticType: E
              constantInitializer: expression_3
                InstanceCreationExpression
                  constructorName: ConstructorName
                    type: NamedType
                      name: E @-1
                      element: <testLibrary>::@enum::E
                      type: E
                    element: <testLibrary>::@enum::E::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @0
                    rightParenthesis: ) @0
                  staticType: E
              inducedGetter: #F10
            #F11 hasImplicitType hasInitializer isConst isEnumConstant isOriginDeclaration isStatic c (nameOffset:42) (firstTokenOffset:42) (offset:42)
              element: <testLibrary>::@enum::E::@field::c
              constantInitializer2: expression_4
                TypeQualifiedConstructorInvocation
                  constructorReference: ConstructorReference2
                    qualifier: ConstructorQualifier
                      name: E @-1
                      element: <testLibrary>::@enum::E
                      type: E
                    element: <testLibrary>::@enum::E::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @0
                    rightParenthesis: ) @0
                  staticType: E
              constantInitializer: expression_5
                InstanceCreationExpression
                  constructorName: ConstructorName
                    type: NamedType
                      name: E @-1
                      element: <testLibrary>::@enum::E
                      type: E
                    element: <testLibrary>::@enum::E::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @0
                    rightParenthesis: ) @0
                  staticType: E
              inducedGetter: #F12
            #F13 isConst isOriginEnumValues isStatic values (nameOffset:<null>) (firstTokenOffset:<null>) (offset:32)
              element: <testLibrary>::@enum::E::@field::values
              constantInitializer2: expression_6
                ListLiteral
                  leftBracket: [ @0
                  elements2
                    UnqualifiedNameExpression
                      name: a @-1
                      resolution: GetterInvocationResolution
                        element: <testLibrary>::@enum::E::@getter::a
                        type: E
                      staticType: E
                    UnqualifiedNameExpression
                      name: b @-1
                      resolution: GetterInvocationResolution
                        element: <testLibrary>::@enum::E::@getter::b
                        type: E
                      staticType: E
                    UnqualifiedNameExpression
                      name: c @-1
                      resolution: GetterInvocationResolution
                        element: <testLibrary>::@enum::E::@getter::c
                        type: E
                      staticType: E
                  elements(v1)
                    SimpleIdentifier
                      token: a @-1
                      element: <testLibrary>::@enum::E::@getter::a
                      staticType: E
                    SimpleIdentifier
                      token: b @-1
                      element: <testLibrary>::@enum::E::@getter::b
                      staticType: E
                    SimpleIdentifier
                      token: c @-1
                      element: <testLibrary>::@enum::E::@getter::c
                      staticType: E
                  rightBracket: ] @0
                  staticType: List<E>
              inducedGetter: #F14
          constructors
            #F15 isConst isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:32)
              element: <testLibrary>::@enum::E::@constructor::new
              typeName: E
          getters
            #F8 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:36)
              element: <testLibrary>::@enum::E::@getter::a
              inducingVariable: #F7
            #F10 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:39)
              element: <testLibrary>::@enum::E::@getter::b
              inducingVariable: #F9
            #F12 isComplete isOriginVariable isStatic c (nameOffset:<null>) (firstTokenOffset:<null>) (offset:42)
              element: <testLibrary>::@enum::E::@getter::c
              inducingVariable: #F11
            #F14 isComplete isOriginVariable isStatic values (nameOffset:<null>) (firstTokenOffset:<null>) (offset:32)
              element: <testLibrary>::@enum::E::@getter::values
              inducingVariable: #F13
      typeAliases
        #F16 F (nameOffset:55) (firstTokenOffset:47) (offset:55)
          element: <testLibrary>::@typeAlias::F
      topLevelVariables
        #F17 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vDynamic (nameOffset:100) (firstTokenOffset:100) (offset:100)
          element: <testLibrary>::@topLevelVariable::vDynamic
          constantInitializer2: expression_7
            TypeLiteral
              type: NamedType
                name: dynamic @111
                element: dynamic
                type: dynamic
              staticType: Type
          inducedGetter: #F18
        #F19 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vNull (nameOffset:126) (firstTokenOffset:126) (offset:126)
          element: <testLibrary>::@topLevelVariable::vNull
          constantInitializer2: expression_8
            TypeLiteral
              type: NamedType
                name: Null @134
                element: dart:core::@class::Null
                type: Null
              staticType: Type
          inducedGetter: #F20
        #F21 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vObject (nameOffset:146) (firstTokenOffset:146) (offset:146)
          element: <testLibrary>::@topLevelVariable::vObject
          constantInitializer2: expression_9
            TypeLiteral
              type: NamedType
                name: Object @156
                element: dart:core::@class::Object
                type: Object
              staticType: Type
          inducedGetter: #F22
        #F23 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vClass (nameOffset:170) (firstTokenOffset:170) (offset:170)
          element: <testLibrary>::@topLevelVariable::vClass
          constantInitializer2: expression_10
            TypeLiteral
              type: NamedType
                name: C @179
                element: <testLibrary>::@class::C
                type: C
              staticType: Type
          inducedGetter: #F24
        #F25 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vGenericClass (nameOffset:188) (firstTokenOffset:188) (offset:188)
          element: <testLibrary>::@topLevelVariable::vGenericClass
          constantInitializer2: expression_11
            TypeLiteral
              type: NamedType
                name: D @204
                element: <testLibrary>::@class::D
                type: D<dynamic>
              staticType: Type
          inducedGetter: #F26
        #F27 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vEnum (nameOffset:213) (firstTokenOffset:213) (offset:213)
          element: <testLibrary>::@topLevelVariable::vEnum
          constantInitializer2: expression_12
            TypeLiteral
              type: NamedType
                name: E @221
                element: <testLibrary>::@enum::E
                type: E
              staticType: Type
          inducedGetter: #F28
        #F29 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vFunctionTypeAlias (nameOffset:230) (firstTokenOffset:230) (offset:230)
          element: <testLibrary>::@topLevelVariable::vFunctionTypeAlias
          constantInitializer2: expression_13
            TypeLiteral
              type: NamedType
                name: F @251
                element: <testLibrary>::@typeAlias::F
                type: dynamic Function(int, String)
                  alias: <testLibrary>::@typeAlias::F
              staticType: Type
          inducedGetter: #F30
      getters
        #F18 isComplete isOriginVariable isStatic vDynamic (nameOffset:<null>) (firstTokenOffset:<null>) (offset:100)
          element: <testLibrary>::@getter::vDynamic
          inducingVariable: #F17
        #F20 isComplete isOriginVariable isStatic vNull (nameOffset:<null>) (firstTokenOffset:<null>) (offset:126)
          element: <testLibrary>::@getter::vNull
          inducingVariable: #F19
        #F22 isComplete isOriginVariable isStatic vObject (nameOffset:<null>) (firstTokenOffset:<null>) (offset:146)
          element: <testLibrary>::@getter::vObject
          inducingVariable: #F21
        #F24 isComplete isOriginVariable isStatic vClass (nameOffset:<null>) (firstTokenOffset:<null>) (offset:170)
          element: <testLibrary>::@getter::vClass
          inducingVariable: #F23
        #F26 isComplete isOriginVariable isStatic vGenericClass (nameOffset:<null>) (firstTokenOffset:<null>) (offset:188)
          element: <testLibrary>::@getter::vGenericClass
          inducingVariable: #F25
        #F28 isComplete isOriginVariable isStatic vEnum (nameOffset:<null>) (firstTokenOffset:<null>) (offset:213)
          element: <testLibrary>::@getter::vEnum
          inducingVariable: #F27
        #F30 isComplete isOriginVariable isStatic vFunctionTypeAlias (nameOffset:<null>) (firstTokenOffset:<null>) (offset:230)
          element: <testLibrary>::@getter::vFunctionTypeAlias
          inducingVariable: #F29
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F2
    isSimplyBounded class D
      reference: <testLibrary>::@class::D
      firstFragment: #F3
      typeParameters
        #E0 T
          firstFragment: #F4
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::D::@constructor::new
          firstFragment: #F5
  enums
    isSimplyBounded enum E
      reference: <testLibrary>::@enum::E
      firstFragment: #F6
      supertype: Enum
      fields
        hasImplicitType hasInitializer isConst isEnumConstant isOriginDeclaration isStatic isTypeInferredFromInitializer a
          reference: <testLibrary>::@enum::E::@field::a
          firstFragment: #F7
          type: E
          constantInitializer2: expression_0
          constantInitializer: expression_1
          getter: <testLibrary>::@enum::E::@getter::a
        hasImplicitType hasInitializer isConst isEnumConstant isOriginDeclaration isStatic isTypeInferredFromInitializer b
          reference: <testLibrary>::@enum::E::@field::b
          firstFragment: #F9
          type: E
          constantInitializer2: expression_2
          constantInitializer: expression_3
          getter: <testLibrary>::@enum::E::@getter::b
        hasImplicitType hasInitializer isConst isEnumConstant isOriginDeclaration isStatic isTypeInferredFromInitializer c
          reference: <testLibrary>::@enum::E::@field::c
          firstFragment: #F11
          type: E
          constantInitializer2: expression_4
          constantInitializer: expression_5
          getter: <testLibrary>::@enum::E::@getter::c
        isConst isOriginEnumValues isStatic values
          reference: <testLibrary>::@enum::E::@field::values
          firstFragment: #F13
          type: List<E>
          constantInitializer2: expression_6
          getter: <testLibrary>::@enum::E::@getter::values
      constructors
        isConst isOriginImplicitDefault new
          reference: <testLibrary>::@enum::E::@constructor::new
          firstFragment: #F15
          superConstructor: dart:core::@class::Enum::@constructor::new
      getters
        isOriginVariable isStatic a
          reference: <testLibrary>::@enum::E::@getter::a
          firstFragment: #F8
          returnType: E
          variable: <testLibrary>::@enum::E::@field::a
        isOriginVariable isStatic b
          reference: <testLibrary>::@enum::E::@getter::b
          firstFragment: #F10
          returnType: E
          variable: <testLibrary>::@enum::E::@field::b
        isOriginVariable isStatic c
          reference: <testLibrary>::@enum::E::@getter::c
          firstFragment: #F12
          returnType: E
          variable: <testLibrary>::@enum::E::@field::c
        isOriginVariable isStatic values
          reference: <testLibrary>::@enum::E::@getter::values
          firstFragment: #F14
          returnType: List<E>
          variable: <testLibrary>::@enum::E::@field::values
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F16
      aliasedType: dynamic Function(int, String)
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vDynamic
      reference: <testLibrary>::@topLevelVariable::vDynamic
      firstFragment: #F17
      type: Type
      constantInitializer2: expression_7
      getter: <testLibrary>::@getter::vDynamic
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vNull
      reference: <testLibrary>::@topLevelVariable::vNull
      firstFragment: #F19
      type: Type
      constantInitializer2: expression_8
      getter: <testLibrary>::@getter::vNull
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vObject
      reference: <testLibrary>::@topLevelVariable::vObject
      firstFragment: #F21
      type: Type
      constantInitializer2: expression_9
      getter: <testLibrary>::@getter::vObject
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vClass
      reference: <testLibrary>::@topLevelVariable::vClass
      firstFragment: #F23
      type: Type
      constantInitializer2: expression_10
      getter: <testLibrary>::@getter::vClass
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vGenericClass
      reference: <testLibrary>::@topLevelVariable::vGenericClass
      firstFragment: #F25
      type: Type
      constantInitializer2: expression_11
      getter: <testLibrary>::@getter::vGenericClass
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vEnum
      reference: <testLibrary>::@topLevelVariable::vEnum
      firstFragment: #F27
      type: Type
      constantInitializer2: expression_12
      getter: <testLibrary>::@getter::vEnum
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vFunctionTypeAlias
      reference: <testLibrary>::@topLevelVariable::vFunctionTypeAlias
      firstFragment: #F29
      type: Type
      constantInitializer2: expression_13
      getter: <testLibrary>::@getter::vFunctionTypeAlias
  getters
    isOriginVariable isStatic vDynamic
      reference: <testLibrary>::@getter::vDynamic
      firstFragment: #F18
      returnType: Type
      variable: <testLibrary>::@topLevelVariable::vDynamic
    isOriginVariable isStatic vNull
      reference: <testLibrary>::@getter::vNull
      firstFragment: #F20
      returnType: Type
      variable: <testLibrary>::@topLevelVariable::vNull
    isOriginVariable isStatic vObject
      reference: <testLibrary>::@getter::vObject
      firstFragment: #F22
      returnType: Type
      variable: <testLibrary>::@topLevelVariable::vObject
    isOriginVariable isStatic vClass
      reference: <testLibrary>::@getter::vClass
      firstFragment: #F24
      returnType: Type
      variable: <testLibrary>::@topLevelVariable::vClass
    isOriginVariable isStatic vGenericClass
      reference: <testLibrary>::@getter::vGenericClass
      firstFragment: #F26
      returnType: Type
      variable: <testLibrary>::@topLevelVariable::vGenericClass
    isOriginVariable isStatic vEnum
      reference: <testLibrary>::@getter::vEnum
      firstFragment: #F28
      returnType: Type
      variable: <testLibrary>::@topLevelVariable::vEnum
    isOriginVariable isStatic vFunctionTypeAlias
      reference: <testLibrary>::@getter::vFunctionTypeAlias
      firstFragment: #F30
      returnType: Type
      variable: <testLibrary>::@topLevelVariable::vFunctionTypeAlias
''');
  }

  test_const_reference_type_functionType() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef F();

class C {
  final f = <F>[];
}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:36) (firstTokenOffset:30) (offset:36)
          element: <testLibrary>::@class::C
          fields
            #F2 hasImplicitType hasInitializer isFinal isOriginDeclaration f (nameOffset:48) (firstTokenOffset:48) (offset:48)
              element: <testLibrary>::@class::C::@field::f
              inducedGetter: #F3
          constructors
            #F4 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:36)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
          getters
            #F3 isComplete isOriginVariable f (nameOffset:<null>) (firstTokenOffset:<null>) (offset:48)
              element: <testLibrary>::@class::C::@getter::f
              inducingVariable: #F2
      typeAliases
        #F5 F (nameOffset:24) (firstTokenOffset:16) (offset:24)
          element: <testLibrary>::@typeAlias::F
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      fields
        hasImplicitType hasInitializer isFinal isOriginDeclaration isTypeInferredFromInitializer f
          reference: <testLibrary>::@class::C::@field::f
          firstFragment: #F2
          type: List<dynamic Function()>
          getter: <testLibrary>::@class::C::@getter::f
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F4
      getters
        isOriginVariable f
          reference: <testLibrary>::@class::C::@getter::f
          firstFragment: #F3
          returnType: List<dynamic Function()>
          variable: <testLibrary>::@class::C::@field::f
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F5
      aliasedType: dynamic Function()
''');
  }

  test_const_reference_type_imported() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {}
enum E {a, b, c}
typedef F = dynamic Function(int a, String b);
''');
    var library = await buildLibrary(r'''
import 'a.dart';

const vClass = C;
const vEnum = E;
const vFunctionTypeAlias = F;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vClass (nameOffset:24) (firstTokenOffset:24) (offset:24)
          element: <testLibrary>::@topLevelVariable::vClass
          constantInitializer2: expression_0
            TypeLiteral
              type: NamedType
                name: C @33
                element: package:test/a.dart::@class::C
                type: C
              staticType: Type
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vEnum (nameOffset:42) (firstTokenOffset:42) (offset:42)
          element: <testLibrary>::@topLevelVariable::vEnum
          constantInitializer2: expression_1
            TypeLiteral
              type: NamedType
                name: E @50
                element: package:test/a.dart::@enum::E
                type: E
              staticType: Type
          inducedGetter: #F4
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vFunctionTypeAlias (nameOffset:59) (firstTokenOffset:59) (offset:59)
          element: <testLibrary>::@topLevelVariable::vFunctionTypeAlias
          constantInitializer2: expression_2
            TypeLiteral
              type: NamedType
                name: F @80
                element: package:test/a.dart::@typeAlias::F
                type: dynamic Function(int, String)
                  alias: package:test/a.dart::@typeAlias::F
              staticType: Type
          inducedGetter: #F6
      getters
        #F2 isComplete isOriginVariable isStatic vClass (nameOffset:<null>) (firstTokenOffset:<null>) (offset:24)
          element: <testLibrary>::@getter::vClass
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic vEnum (nameOffset:<null>) (firstTokenOffset:<null>) (offset:42)
          element: <testLibrary>::@getter::vEnum
          inducingVariable: #F3
        #F6 isComplete isOriginVariable isStatic vFunctionTypeAlias (nameOffset:<null>) (firstTokenOffset:<null>) (offset:59)
          element: <testLibrary>::@getter::vFunctionTypeAlias
          inducingVariable: #F5
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vClass
      reference: <testLibrary>::@topLevelVariable::vClass
      firstFragment: #F1
      type: Type
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::vClass
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vEnum
      reference: <testLibrary>::@topLevelVariable::vEnum
      firstFragment: #F3
      type: Type
      constantInitializer2: expression_1
      getter: <testLibrary>::@getter::vEnum
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vFunctionTypeAlias
      reference: <testLibrary>::@topLevelVariable::vFunctionTypeAlias
      firstFragment: #F5
      type: Type
      constantInitializer2: expression_2
      getter: <testLibrary>::@getter::vFunctionTypeAlias
  getters
    isOriginVariable isStatic vClass
      reference: <testLibrary>::@getter::vClass
      firstFragment: #F2
      returnType: Type
      variable: <testLibrary>::@topLevelVariable::vClass
    isOriginVariable isStatic vEnum
      reference: <testLibrary>::@getter::vEnum
      firstFragment: #F4
      returnType: Type
      variable: <testLibrary>::@topLevelVariable::vEnum
    isOriginVariable isStatic vFunctionTypeAlias
      reference: <testLibrary>::@getter::vFunctionTypeAlias
      firstFragment: #F6
      returnType: Type
      variable: <testLibrary>::@topLevelVariable::vFunctionTypeAlias
''');
  }

  test_const_reference_type_imported_withPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {}
enum E {a, b, c}
typedef F = dynamic Function(int a, String b);
''');
    var library = await buildLibrary(r'''
import 'a.dart' as p;

const vClass = p.C;
const vEnum = p.E;
const vFunctionTypeAlias = p.F;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart as p (nameOffset:19) (firstTokenOffset:<null>) (offset:19)
      prefixes
        <testLibraryFragment>::@prefix::p
          fragments: @19
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vClass (nameOffset:29) (firstTokenOffset:29) (offset:29)
          element: <testLibrary>::@topLevelVariable::vClass
          constantInitializer2: expression_0
            TypeLiteral
              type: NamedType
                importPrefix: ImportPrefixReference
                  name: p @38
                  period: . @39
                  element: <testLibraryFragment>::@prefix::p
                name: C @40
                element: package:test/a.dart::@class::C
                type: C
              staticType: Type
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vEnum (nameOffset:49) (firstTokenOffset:49) (offset:49)
          element: <testLibrary>::@topLevelVariable::vEnum
          constantInitializer2: expression_1
            TypeLiteral
              type: NamedType
                importPrefix: ImportPrefixReference
                  name: p @57
                  period: . @58
                  element: <testLibraryFragment>::@prefix::p
                name: E @59
                element: package:test/a.dart::@enum::E
                type: E
              staticType: Type
          inducedGetter: #F4
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vFunctionTypeAlias (nameOffset:68) (firstTokenOffset:68) (offset:68)
          element: <testLibrary>::@topLevelVariable::vFunctionTypeAlias
          constantInitializer2: expression_2
            TypeLiteral
              type: NamedType
                importPrefix: ImportPrefixReference
                  name: p @89
                  period: . @90
                  element: <testLibraryFragment>::@prefix::p
                name: F @91
                element: package:test/a.dart::@typeAlias::F
                type: dynamic Function(int, String)
                  alias: package:test/a.dart::@typeAlias::F
              staticType: Type
          inducedGetter: #F6
      getters
        #F2 isComplete isOriginVariable isStatic vClass (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
          element: <testLibrary>::@getter::vClass
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic vEnum (nameOffset:<null>) (firstTokenOffset:<null>) (offset:49)
          element: <testLibrary>::@getter::vEnum
          inducingVariable: #F3
        #F6 isComplete isOriginVariable isStatic vFunctionTypeAlias (nameOffset:<null>) (firstTokenOffset:<null>) (offset:68)
          element: <testLibrary>::@getter::vFunctionTypeAlias
          inducingVariable: #F5
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vClass
      reference: <testLibrary>::@topLevelVariable::vClass
      firstFragment: #F1
      type: Type
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::vClass
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vEnum
      reference: <testLibrary>::@topLevelVariable::vEnum
      firstFragment: #F3
      type: Type
      constantInitializer2: expression_1
      getter: <testLibrary>::@getter::vEnum
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vFunctionTypeAlias
      reference: <testLibrary>::@topLevelVariable::vFunctionTypeAlias
      firstFragment: #F5
      type: Type
      constantInitializer2: expression_2
      getter: <testLibrary>::@getter::vFunctionTypeAlias
  getters
    isOriginVariable isStatic vClass
      reference: <testLibrary>::@getter::vClass
      firstFragment: #F2
      returnType: Type
      variable: <testLibrary>::@topLevelVariable::vClass
    isOriginVariable isStatic vEnum
      reference: <testLibrary>::@getter::vEnum
      firstFragment: #F4
      returnType: Type
      variable: <testLibrary>::@topLevelVariable::vEnum
    isOriginVariable isStatic vFunctionTypeAlias
      reference: <testLibrary>::@getter::vFunctionTypeAlias
      firstFragment: #F6
      returnType: Type
      variable: <testLibrary>::@topLevelVariable::vFunctionTypeAlias
''');
  }

  test_const_reference_type_typeParameter() async {
    var library = await buildLibrary(r'''
class C<T> {
  final f = <T>[];
}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          typeParameters
            #F2 T (nameOffset:8) (firstTokenOffset:8) (offset:8)
              element: #E0 T
          fields
            #F3 hasImplicitType hasInitializer isFinal isOriginDeclaration f (nameOffset:21) (firstTokenOffset:21) (offset:21)
              element: <testLibrary>::@class::C::@field::f
              inducedGetter: #F4
          constructors
            #F5 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
          getters
            #F4 isComplete isOriginVariable f (nameOffset:<null>) (firstTokenOffset:<null>) (offset:21)
              element: <testLibrary>::@class::C::@getter::f
              inducingVariable: #F3
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      fields
        hasEnclosingTypeParameterReference hasImplicitType hasInitializer isFinal isOriginDeclaration isTypeInferredFromInitializer f
          reference: <testLibrary>::@class::C::@field::f
          firstFragment: #F3
          type: List<T>
          getter: <testLibrary>::@class::C::@getter::f
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F5
      getters
        hasEnclosingTypeParameterReference isOriginVariable f
          reference: <testLibrary>::@class::C::@getter::f
          firstFragment: #F4
          returnType: List<T>
          variable: <testLibrary>::@class::C::@field::f
''');
  }

  test_const_reference_typeAlias_invalidType() async {
    var library = await buildLibrary(r'''
typedef A = Unknown;

const V = A.foo;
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
      topLevelVariables
        #F2 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:28) (firstTokenOffset:28) (offset:28)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            ReceiverPropertyExtraction
              receiver: StaticQualifier
                name: A @32
                element: <testLibrary>::@typeAlias::A
              operator: . @33
              name: foo @34
              resolution: InvalidNamedReadResolution
                recoveryElement: <null>
              staticType: InvalidType
          constantInitializer: expression_1
            PrefixedIdentifier
              prefix: SimpleIdentifier
                token: A @32
                element: <testLibrary>::@typeAlias::A
                staticType: null
              period: . @33
              identifier: SimpleIdentifier
                token: foo @34
                element: <null>
                staticType: InvalidType
              element: <null>
              staticType: InvalidType
          inducedGetter: #F3
      getters
        #F3 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:28)
          element: <testLibrary>::@getter::V
          inducingVariable: #F2
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      aliasedType: InvalidType
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F2
      type: InvalidType
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F3
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_reference_typeAlias_recordType() async {
    var library = await buildLibrary(r'''
typedef A = (int,);

const V = A.hashCode;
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
      topLevelVariables
        #F2 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:27) (firstTokenOffset:27) (offset:27)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            ReceiverPropertyExtraction
              receiver: StaticQualifier
                name: A @31
                element: <testLibrary>::@typeAlias::A
              operator: . @32
              name: hashCode @33
              resolution: InvalidNamedReadResolution
                recoveryElement: <null>
              staticType: InvalidType
          constantInitializer: expression_1
            PrefixedIdentifier
              prefix: SimpleIdentifier
                token: A @31
                element: <testLibrary>::@typeAlias::A
                staticType: null
              period: . @32
              identifier: SimpleIdentifier
                token: hashCode @33
                element: <null>
                staticType: InvalidType
              element: <null>
              staticType: InvalidType
          inducedGetter: #F3
      getters
        #F3 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:27)
          element: <testLibrary>::@getter::V
          inducingVariable: #F2
  typeAliases
    isSimplyBounded A
      reference: <testLibrary>::@typeAlias::A
      firstFragment: #F1
      aliasedType: (int,)
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F2
      type: InvalidType
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F3
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_reference_unresolved_prefix0() async {
    var library = await buildLibrary(r'''
const V = foo;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            UnqualifiedNameExpression
              name: foo @10
              resolution: InvalidNamedReadResolution
                recoveryElement: <null>
              staticType: InvalidType
          constantInitializer: expression_1
            SimpleIdentifier
              token: foo @10
              element: <null>
              staticType: InvalidType
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: InvalidType
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_reference_unresolved_prefix1() async {
    var library = await buildLibrary(r'''
class C {}

const V = C.foo;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          constructors
            #F2 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
      topLevelVariables
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:18) (firstTokenOffset:18) (offset:18)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            ReceiverPropertyExtraction
              receiver: StaticQualifier
                name: C @22
                element: <testLibrary>::@class::C
              operator: . @23
              name: foo @24
              resolution: InvalidNamedReadResolution
                recoveryElement: <null>
              staticType: InvalidType
          constantInitializer: expression_1
            PrefixedIdentifier
              prefix: SimpleIdentifier
                token: C @22
                element: <testLibrary>::@class::C
                staticType: null
              period: . @23
              identifier: SimpleIdentifier
                token: foo @24
                element: <null>
                staticType: InvalidType
              element: <null>
              staticType: InvalidType
          inducedGetter: #F4
      getters
        #F4 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:18)
          element: <testLibrary>::@getter::V
          inducingVariable: #F3
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F2
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F3
      type: InvalidType
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F4
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_reference_unresolved_prefix2() async {
    newFile('$testPackageLibPath/foo.dart', r'''
class C {}
''');
    var library = await buildLibrary(r'''
import 'foo.dart' as p;

const V = p.C.foo;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/foo.dart as p (nameOffset:21) (firstTokenOffset:<null>) (offset:21)
      prefixes
        <testLibraryFragment>::@prefix::p
          fragments: @21
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic V (nameOffset:31) (firstTokenOffset:31) (offset:31)
          element: <testLibrary>::@topLevelVariable::V
          constantInitializer2: expression_0
            ReceiverPropertyExtraction
              receiver: StaticQualifier
                importPrefix: ImportPrefixReference
                  name: p @35
                  period: . @36
                  element: <testLibraryFragment>::@prefix::p
                name: C @37
                element: package:test/foo.dart::@class::C
              operator: . @38
              name: foo @39
              resolution: InvalidNamedReadResolution
                recoveryElement: <null>
              staticType: InvalidType
          constantInitializer: expression_1
            PropertyAccess
              target: PrefixedIdentifier
                prefix: SimpleIdentifier
                  token: p @35
                  element: <testLibraryFragment>::@prefix::p
                  staticType: null
                period: . @36
                identifier: SimpleIdentifier
                  token: C @37
                  element: package:test/foo.dart::@class::C
                  staticType: null
                element: package:test/foo.dart::@class::C
                staticType: null
              operator: . @38
              propertyName: SimpleIdentifier
                token: foo @39
                element: <null>
                staticType: InvalidType
              staticType: InvalidType
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic V (nameOffset:<null>) (firstTokenOffset:<null>) (offset:31)
          element: <testLibrary>::@getter::V
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer V
      reference: <testLibrary>::@topLevelVariable::V
      firstFragment: #F1
      type: InvalidType
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::V
  getters
    isOriginVariable isStatic V
      reference: <testLibrary>::@getter::V
      firstFragment: #F2
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::V
''');
  }

  test_const_set_if() async {
    var library = await buildLibrary(r'''
const Object x = const <int>{if (true) 1};
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:13) (firstTokenOffset:13) (offset:13)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            SetOrMapLiteral
              constKeyword: const @17
              typeArguments: TypeArgumentList
                leftBracket: < @23
                arguments
                  NamedType
                    name: int @24
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @27
              leftBracket: { @28
              elements2
                IfElement
                  ifKeyword: if @29
                  leftParenthesis: ( @32
                  expression2: BooleanLiteral
                    literal: true @33
                    staticType: bool
                  rightParenthesis: ) @37
                  thenElement2: IntegerLiteral
                    literal: 1 @39
                    staticType: int
              rightBracket: } @40
              isMap: false
              staticType: Set<int>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:13)
          element: <testLibrary>::@getter::x
          inducingVariable: #F1
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F1
      type: Object
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F2
      returnType: Object
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_set_inferredType() async {
    // The summary needs to contain enough information so that when the constant
    // is resynthesized, the constant value can get the type that was computed
    // by type inference.
    var library = await buildLibrary(r'''
const Object x = const {1};
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:13) (firstTokenOffset:13) (offset:13)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            SetOrMapLiteral
              constKeyword: const @17
              leftBracket: { @23
              elements2
                IntegerLiteral
                  literal: 1 @24
                  staticType: int
              rightBracket: } @25
              isMap: false
              staticType: Set<int>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:13)
          element: <testLibrary>::@getter::x
          inducingVariable: #F1
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F1
      type: Object
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F2
      returnType: Object
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_set_spread() async {
    var library = await buildLibrary(r'''
const Object x = const <int>{
  ...<int>{1},
};
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:13) (firstTokenOffset:13) (offset:13)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            SetOrMapLiteral
              constKeyword: const @17
              typeArguments: TypeArgumentList
                leftBracket: < @23
                arguments
                  NamedType
                    name: int @24
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @27
              leftBracket: { @28
              elements2
                SpreadElement
                  spreadOperator: ... @32
                  expression2: SetOrMapLiteral
                    typeArguments: TypeArgumentList
                      leftBracket: < @35
                      arguments
                        NamedType
                          name: int @36
                          element: dart:core::@class::int
                          type: int
                      rightBracket: > @39
                    leftBracket: { @40
                    elements2
                      IntegerLiteral
                        literal: 1 @41
                        staticType: int
                    rightBracket: } @42
                    isMap: false
                    staticType: Set<int>
              rightBracket: } @45
              isMap: false
              staticType: Set<int>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:13)
          element: <testLibrary>::@getter::x
          inducingVariable: #F1
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F1
      type: Object
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F2
      returnType: Object
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_set_spread_null_aware() async {
    var library = await buildLibrary(r'''
const Object x = const <int>{
  ...?<int>{1},
};
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:13) (firstTokenOffset:13) (offset:13)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            SetOrMapLiteral
              constKeyword: const @17
              typeArguments: TypeArgumentList
                leftBracket: < @23
                arguments
                  NamedType
                    name: int @24
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @27
              leftBracket: { @28
              elements2
                SpreadElement
                  spreadOperator: ...? @32
                  expression2: SetOrMapLiteral
                    typeArguments: TypeArgumentList
                      leftBracket: < @36
                      arguments
                        NamedType
                          name: int @37
                          element: dart:core::@class::int
                          type: int
                      rightBracket: > @40
                    leftBracket: { @41
                    elements2
                      IntegerLiteral
                        literal: 1 @42
                        staticType: int
                    rightBracket: } @43
                    isMap: false
                    staticType: Set<int>
              rightBracket: } @46
              isMap: false
              staticType: Set<int>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:13)
          element: <testLibrary>::@getter::x
          inducingVariable: #F1
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F1
      type: Object
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::x
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F2
      returnType: Object
      variable: <testLibrary>::@topLevelVariable::x
''');
  }

  test_const_topLevel_binary() async {
    var library = await buildLibrary(r'''
const vEqual = 1 == 2;
const vAnd = true && false;
const vOr = false || true;
const vBitXor = 1 ^ 2;
const vBitAnd = 1 & 2;
const vBitOr = 1 | 2;
const vBitShiftLeft = 1 << 2;
const vBitShiftRight = 1 >> 2;
const vAdd = 1 + 2;
const vSubtract = 1 - 2;
const vMiltiply = 1 * 2;
const vDivide = 1 / 2;
const vFloorDivide = 1 ~/ 2;
const vModulo = 1 % 2;
const vGreater = 1 > 2;
const vGreaterEqual = 1 >= 2;
const vLess = 1 < 2;
const vLessEqual = 1 <= 2;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vEqual (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::vEqual
          constantInitializer2: expression_0
            BinaryOperatorInvocation
              leftOperand: IntegerLiteral
                literal: 1 @15
                staticType: int
              operator: == @17
              rightOperand: IntegerLiteral
                literal: 2 @20
                staticType: int
              binaryOperator: equal
              element: dart:core::@class::num::@method::==
              staticType: bool
          constantInitializer: expression_1
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @15
                staticType: int
              operator: == @17
              rightOperand: IntegerLiteral
                literal: 2 @20
                staticType: int
              element: dart:core::@class::num::@method::==
              staticInvokeType: bool Function(Object)
              staticType: bool
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vAnd (nameOffset:29) (firstTokenOffset:29) (offset:29)
          element: <testLibrary>::@topLevelVariable::vAnd
          constantInitializer2: expression_2
            LogicalAnd
              leftOperand: BooleanLiteral
                literal: true @36
                staticType: bool
              operator: && @41
              rightOperand: BooleanLiteral
                literal: false @44
                staticType: bool
              staticType: bool
          constantInitializer: expression_3
            BinaryExpression
              leftOperand: BooleanLiteral
                literal: true @36
                staticType: bool
              operator: && @41
              rightOperand: BooleanLiteral
                literal: false @44
                staticType: bool
              element: <null>
              staticInvokeType: null
              staticType: bool
          inducedGetter: #F4
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vOr (nameOffset:57) (firstTokenOffset:57) (offset:57)
          element: <testLibrary>::@topLevelVariable::vOr
          constantInitializer2: expression_4
            LogicalOr
              leftOperand: BooleanLiteral
                literal: false @63
                staticType: bool
              operator: || @69
              rightOperand: BooleanLiteral
                literal: true @72
                staticType: bool
              staticType: bool
          constantInitializer: expression_5
            BinaryExpression
              leftOperand: BooleanLiteral
                literal: false @63
                staticType: bool
              operator: || @69
              rightOperand: BooleanLiteral
                literal: true @72
                staticType: bool
              element: <null>
              staticInvokeType: null
              staticType: bool
          inducedGetter: #F6
        #F7 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vBitXor (nameOffset:84) (firstTokenOffset:84) (offset:84)
          element: <testLibrary>::@topLevelVariable::vBitXor
          constantInitializer2: expression_6
            BinaryOperatorInvocation
              leftOperand: IntegerLiteral
                literal: 1 @94
                staticType: int
              operator: ^ @96
              rightOperand: IntegerLiteral
                literal: 2 @98
                staticType: int
              binaryOperator: bitwiseXor
              element: dart:core::@class::int::@method::^
              staticType: int
          constantInitializer: expression_7
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @94
                staticType: int
              operator: ^ @96
              rightOperand: IntegerLiteral
                literal: 2 @98
                staticType: int
              element: dart:core::@class::int::@method::^
              staticInvokeType: int Function(int)
              staticType: int
          inducedGetter: #F8
        #F9 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vBitAnd (nameOffset:107) (firstTokenOffset:107) (offset:107)
          element: <testLibrary>::@topLevelVariable::vBitAnd
          constantInitializer2: expression_8
            BinaryOperatorInvocation
              leftOperand: IntegerLiteral
                literal: 1 @117
                staticType: int
              operator: & @119
              rightOperand: IntegerLiteral
                literal: 2 @121
                staticType: int
              binaryOperator: bitwiseAnd
              element: dart:core::@class::int::@method::&
              staticType: int
          constantInitializer: expression_9
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @117
                staticType: int
              operator: & @119
              rightOperand: IntegerLiteral
                literal: 2 @121
                staticType: int
              element: dart:core::@class::int::@method::&
              staticInvokeType: int Function(int)
              staticType: int
          inducedGetter: #F10
        #F11 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vBitOr (nameOffset:130) (firstTokenOffset:130) (offset:130)
          element: <testLibrary>::@topLevelVariable::vBitOr
          constantInitializer2: expression_10
            BinaryOperatorInvocation
              leftOperand: IntegerLiteral
                literal: 1 @139
                staticType: int
              operator: | @141
              rightOperand: IntegerLiteral
                literal: 2 @143
                staticType: int
              binaryOperator: bitwiseOr
              element: dart:core::@class::int::@method::|
              staticType: int
          constantInitializer: expression_11
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @139
                staticType: int
              operator: | @141
              rightOperand: IntegerLiteral
                literal: 2 @143
                staticType: int
              element: dart:core::@class::int::@method::|
              staticInvokeType: int Function(int)
              staticType: int
          inducedGetter: #F12
        #F13 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vBitShiftLeft (nameOffset:152) (firstTokenOffset:152) (offset:152)
          element: <testLibrary>::@topLevelVariable::vBitShiftLeft
          constantInitializer2: expression_12
            BinaryOperatorInvocation
              leftOperand: IntegerLiteral
                literal: 1 @168
                staticType: int
              operator: << @170
              rightOperand: IntegerLiteral
                literal: 2 @173
                staticType: int
              binaryOperator: shiftLeft
              element: dart:core::@class::int::@method::<<
              staticType: int
          constantInitializer: expression_13
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @168
                staticType: int
              operator: << @170
              rightOperand: IntegerLiteral
                literal: 2 @173
                staticType: int
              element: dart:core::@class::int::@method::<<
              staticInvokeType: int Function(int)
              staticType: int
          inducedGetter: #F14
        #F15 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vBitShiftRight (nameOffset:182) (firstTokenOffset:182) (offset:182)
          element: <testLibrary>::@topLevelVariable::vBitShiftRight
          constantInitializer2: expression_14
            BinaryOperatorInvocation
              leftOperand: IntegerLiteral
                literal: 1 @199
                staticType: int
              operator: >> @201
              rightOperand: IntegerLiteral
                literal: 2 @204
                staticType: int
              binaryOperator: shiftRight
              element: dart:core::@class::int::@method::>>
              staticType: int
          constantInitializer: expression_15
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @199
                staticType: int
              operator: >> @201
              rightOperand: IntegerLiteral
                literal: 2 @204
                staticType: int
              element: dart:core::@class::int::@method::>>
              staticInvokeType: int Function(int)
              staticType: int
          inducedGetter: #F16
        #F17 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vAdd (nameOffset:213) (firstTokenOffset:213) (offset:213)
          element: <testLibrary>::@topLevelVariable::vAdd
          constantInitializer2: expression_16
            BinaryOperatorInvocation
              leftOperand: IntegerLiteral
                literal: 1 @220
                staticType: int
              operator: + @222
              rightOperand: IntegerLiteral
                literal: 2 @224
                staticType: int
              binaryOperator: add
              element: dart:core::@class::num::@method::+
              staticType: int
          constantInitializer: expression_17
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @220
                staticType: int
              operator: + @222
              rightOperand: IntegerLiteral
                literal: 2 @224
                staticType: int
              element: dart:core::@class::num::@method::+
              staticInvokeType: num Function(num)
              staticType: int
          inducedGetter: #F18
        #F19 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vSubtract (nameOffset:233) (firstTokenOffset:233) (offset:233)
          element: <testLibrary>::@topLevelVariable::vSubtract
          constantInitializer2: expression_18
            BinaryOperatorInvocation
              leftOperand: IntegerLiteral
                literal: 1 @245
                staticType: int
              operator: - @247
              rightOperand: IntegerLiteral
                literal: 2 @249
                staticType: int
              binaryOperator: subtract
              element: dart:core::@class::num::@method::-
              staticType: int
          constantInitializer: expression_19
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @245
                staticType: int
              operator: - @247
              rightOperand: IntegerLiteral
                literal: 2 @249
                staticType: int
              element: dart:core::@class::num::@method::-
              staticInvokeType: num Function(num)
              staticType: int
          inducedGetter: #F20
        #F21 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vMiltiply (nameOffset:258) (firstTokenOffset:258) (offset:258)
          element: <testLibrary>::@topLevelVariable::vMiltiply
          constantInitializer2: expression_20
            BinaryOperatorInvocation
              leftOperand: IntegerLiteral
                literal: 1 @270
                staticType: int
              operator: * @272
              rightOperand: IntegerLiteral
                literal: 2 @274
                staticType: int
              binaryOperator: multiply
              element: dart:core::@class::num::@method::*
              staticType: int
          constantInitializer: expression_21
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @270
                staticType: int
              operator: * @272
              rightOperand: IntegerLiteral
                literal: 2 @274
                staticType: int
              element: dart:core::@class::num::@method::*
              staticInvokeType: num Function(num)
              staticType: int
          inducedGetter: #F22
        #F23 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vDivide (nameOffset:283) (firstTokenOffset:283) (offset:283)
          element: <testLibrary>::@topLevelVariable::vDivide
          constantInitializer2: expression_22
            BinaryOperatorInvocation
              leftOperand: IntegerLiteral
                literal: 1 @293
                staticType: int
              operator: / @295
              rightOperand: IntegerLiteral
                literal: 2 @297
                staticType: int
              binaryOperator: divide
              element: dart:core::@class::num::@method::/
              staticType: double
          constantInitializer: expression_23
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @293
                staticType: int
              operator: / @295
              rightOperand: IntegerLiteral
                literal: 2 @297
                staticType: int
              element: dart:core::@class::num::@method::/
              staticInvokeType: double Function(num)
              staticType: double
          inducedGetter: #F24
        #F25 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vFloorDivide (nameOffset:306) (firstTokenOffset:306) (offset:306)
          element: <testLibrary>::@topLevelVariable::vFloorDivide
          constantInitializer2: expression_24
            BinaryOperatorInvocation
              leftOperand: IntegerLiteral
                literal: 1 @321
                staticType: int
              operator: ~/ @323
              rightOperand: IntegerLiteral
                literal: 2 @326
                staticType: int
              binaryOperator: truncatingDivide
              element: dart:core::@class::num::@method::~/
              staticType: int
          constantInitializer: expression_25
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @321
                staticType: int
              operator: ~/ @323
              rightOperand: IntegerLiteral
                literal: 2 @326
                staticType: int
              element: dart:core::@class::num::@method::~/
              staticInvokeType: int Function(num)
              staticType: int
          inducedGetter: #F26
        #F27 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vModulo (nameOffset:335) (firstTokenOffset:335) (offset:335)
          element: <testLibrary>::@topLevelVariable::vModulo
          constantInitializer2: expression_26
            BinaryOperatorInvocation
              leftOperand: IntegerLiteral
                literal: 1 @345
                staticType: int
              operator: % @347
              rightOperand: IntegerLiteral
                literal: 2 @349
                staticType: int
              binaryOperator: modulo
              element: dart:core::@class::num::@method::%
              staticType: int
          constantInitializer: expression_27
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @345
                staticType: int
              operator: % @347
              rightOperand: IntegerLiteral
                literal: 2 @349
                staticType: int
              element: dart:core::@class::num::@method::%
              staticInvokeType: num Function(num)
              staticType: int
          inducedGetter: #F28
        #F29 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vGreater (nameOffset:358) (firstTokenOffset:358) (offset:358)
          element: <testLibrary>::@topLevelVariable::vGreater
          constantInitializer2: expression_28
            BinaryOperatorInvocation
              leftOperand: IntegerLiteral
                literal: 1 @369
                staticType: int
              operator: > @371
              rightOperand: IntegerLiteral
                literal: 2 @373
                staticType: int
              binaryOperator: greaterThan
              element: dart:core::@class::num::@method::>
              staticType: bool
          constantInitializer: expression_29
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @369
                staticType: int
              operator: > @371
              rightOperand: IntegerLiteral
                literal: 2 @373
                staticType: int
              element: dart:core::@class::num::@method::>
              staticInvokeType: bool Function(num)
              staticType: bool
          inducedGetter: #F30
        #F31 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vGreaterEqual (nameOffset:382) (firstTokenOffset:382) (offset:382)
          element: <testLibrary>::@topLevelVariable::vGreaterEqual
          constantInitializer2: expression_30
            BinaryOperatorInvocation
              leftOperand: IntegerLiteral
                literal: 1 @398
                staticType: int
              operator: >= @400
              rightOperand: IntegerLiteral
                literal: 2 @403
                staticType: int
              binaryOperator: greaterThanOrEqual
              element: dart:core::@class::num::@method::>=
              staticType: bool
          constantInitializer: expression_31
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @398
                staticType: int
              operator: >= @400
              rightOperand: IntegerLiteral
                literal: 2 @403
                staticType: int
              element: dart:core::@class::num::@method::>=
              staticInvokeType: bool Function(num)
              staticType: bool
          inducedGetter: #F32
        #F33 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vLess (nameOffset:412) (firstTokenOffset:412) (offset:412)
          element: <testLibrary>::@topLevelVariable::vLess
          constantInitializer2: expression_32
            BinaryOperatorInvocation
              leftOperand: IntegerLiteral
                literal: 1 @420
                staticType: int
              operator: < @422
              rightOperand: IntegerLiteral
                literal: 2 @424
                staticType: int
              binaryOperator: lessThan
              element: dart:core::@class::num::@method::<
              staticType: bool
          constantInitializer: expression_33
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @420
                staticType: int
              operator: < @422
              rightOperand: IntegerLiteral
                literal: 2 @424
                staticType: int
              element: dart:core::@class::num::@method::<
              staticInvokeType: bool Function(num)
              staticType: bool
          inducedGetter: #F34
        #F35 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vLessEqual (nameOffset:433) (firstTokenOffset:433) (offset:433)
          element: <testLibrary>::@topLevelVariable::vLessEqual
          constantInitializer2: expression_34
            BinaryOperatorInvocation
              leftOperand: IntegerLiteral
                literal: 1 @446
                staticType: int
              operator: <= @448
              rightOperand: IntegerLiteral
                literal: 2 @451
                staticType: int
              binaryOperator: lessThanOrEqual
              element: dart:core::@class::num::@method::<=
              staticType: bool
          constantInitializer: expression_35
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @446
                staticType: int
              operator: <= @448
              rightOperand: IntegerLiteral
                literal: 2 @451
                staticType: int
              element: dart:core::@class::num::@method::<=
              staticInvokeType: bool Function(num)
              staticType: bool
          inducedGetter: #F36
      getters
        #F2 isComplete isOriginVariable isStatic vEqual (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::vEqual
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic vAnd (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
          element: <testLibrary>::@getter::vAnd
          inducingVariable: #F3
        #F6 isComplete isOriginVariable isStatic vOr (nameOffset:<null>) (firstTokenOffset:<null>) (offset:57)
          element: <testLibrary>::@getter::vOr
          inducingVariable: #F5
        #F8 isComplete isOriginVariable isStatic vBitXor (nameOffset:<null>) (firstTokenOffset:<null>) (offset:84)
          element: <testLibrary>::@getter::vBitXor
          inducingVariable: #F7
        #F10 isComplete isOriginVariable isStatic vBitAnd (nameOffset:<null>) (firstTokenOffset:<null>) (offset:107)
          element: <testLibrary>::@getter::vBitAnd
          inducingVariable: #F9
        #F12 isComplete isOriginVariable isStatic vBitOr (nameOffset:<null>) (firstTokenOffset:<null>) (offset:130)
          element: <testLibrary>::@getter::vBitOr
          inducingVariable: #F11
        #F14 isComplete isOriginVariable isStatic vBitShiftLeft (nameOffset:<null>) (firstTokenOffset:<null>) (offset:152)
          element: <testLibrary>::@getter::vBitShiftLeft
          inducingVariable: #F13
        #F16 isComplete isOriginVariable isStatic vBitShiftRight (nameOffset:<null>) (firstTokenOffset:<null>) (offset:182)
          element: <testLibrary>::@getter::vBitShiftRight
          inducingVariable: #F15
        #F18 isComplete isOriginVariable isStatic vAdd (nameOffset:<null>) (firstTokenOffset:<null>) (offset:213)
          element: <testLibrary>::@getter::vAdd
          inducingVariable: #F17
        #F20 isComplete isOriginVariable isStatic vSubtract (nameOffset:<null>) (firstTokenOffset:<null>) (offset:233)
          element: <testLibrary>::@getter::vSubtract
          inducingVariable: #F19
        #F22 isComplete isOriginVariable isStatic vMiltiply (nameOffset:<null>) (firstTokenOffset:<null>) (offset:258)
          element: <testLibrary>::@getter::vMiltiply
          inducingVariable: #F21
        #F24 isComplete isOriginVariable isStatic vDivide (nameOffset:<null>) (firstTokenOffset:<null>) (offset:283)
          element: <testLibrary>::@getter::vDivide
          inducingVariable: #F23
        #F26 isComplete isOriginVariable isStatic vFloorDivide (nameOffset:<null>) (firstTokenOffset:<null>) (offset:306)
          element: <testLibrary>::@getter::vFloorDivide
          inducingVariable: #F25
        #F28 isComplete isOriginVariable isStatic vModulo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:335)
          element: <testLibrary>::@getter::vModulo
          inducingVariable: #F27
        #F30 isComplete isOriginVariable isStatic vGreater (nameOffset:<null>) (firstTokenOffset:<null>) (offset:358)
          element: <testLibrary>::@getter::vGreater
          inducingVariable: #F29
        #F32 isComplete isOriginVariable isStatic vGreaterEqual (nameOffset:<null>) (firstTokenOffset:<null>) (offset:382)
          element: <testLibrary>::@getter::vGreaterEqual
          inducingVariable: #F31
        #F34 isComplete isOriginVariable isStatic vLess (nameOffset:<null>) (firstTokenOffset:<null>) (offset:412)
          element: <testLibrary>::@getter::vLess
          inducingVariable: #F33
        #F36 isComplete isOriginVariable isStatic vLessEqual (nameOffset:<null>) (firstTokenOffset:<null>) (offset:433)
          element: <testLibrary>::@getter::vLessEqual
          inducingVariable: #F35
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vEqual
      reference: <testLibrary>::@topLevelVariable::vEqual
      firstFragment: #F1
      type: bool
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::vEqual
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vAnd
      reference: <testLibrary>::@topLevelVariable::vAnd
      firstFragment: #F3
      type: bool
      constantInitializer2: expression_2
      constantInitializer: expression_3
      getter: <testLibrary>::@getter::vAnd
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vOr
      reference: <testLibrary>::@topLevelVariable::vOr
      firstFragment: #F5
      type: bool
      constantInitializer2: expression_4
      constantInitializer: expression_5
      getter: <testLibrary>::@getter::vOr
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vBitXor
      reference: <testLibrary>::@topLevelVariable::vBitXor
      firstFragment: #F7
      type: int
      constantInitializer2: expression_6
      constantInitializer: expression_7
      getter: <testLibrary>::@getter::vBitXor
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vBitAnd
      reference: <testLibrary>::@topLevelVariable::vBitAnd
      firstFragment: #F9
      type: int
      constantInitializer2: expression_8
      constantInitializer: expression_9
      getter: <testLibrary>::@getter::vBitAnd
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vBitOr
      reference: <testLibrary>::@topLevelVariable::vBitOr
      firstFragment: #F11
      type: int
      constantInitializer2: expression_10
      constantInitializer: expression_11
      getter: <testLibrary>::@getter::vBitOr
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vBitShiftLeft
      reference: <testLibrary>::@topLevelVariable::vBitShiftLeft
      firstFragment: #F13
      type: int
      constantInitializer2: expression_12
      constantInitializer: expression_13
      getter: <testLibrary>::@getter::vBitShiftLeft
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vBitShiftRight
      reference: <testLibrary>::@topLevelVariable::vBitShiftRight
      firstFragment: #F15
      type: int
      constantInitializer2: expression_14
      constantInitializer: expression_15
      getter: <testLibrary>::@getter::vBitShiftRight
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vAdd
      reference: <testLibrary>::@topLevelVariable::vAdd
      firstFragment: #F17
      type: int
      constantInitializer2: expression_16
      constantInitializer: expression_17
      getter: <testLibrary>::@getter::vAdd
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vSubtract
      reference: <testLibrary>::@topLevelVariable::vSubtract
      firstFragment: #F19
      type: int
      constantInitializer2: expression_18
      constantInitializer: expression_19
      getter: <testLibrary>::@getter::vSubtract
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vMiltiply
      reference: <testLibrary>::@topLevelVariable::vMiltiply
      firstFragment: #F21
      type: int
      constantInitializer2: expression_20
      constantInitializer: expression_21
      getter: <testLibrary>::@getter::vMiltiply
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vDivide
      reference: <testLibrary>::@topLevelVariable::vDivide
      firstFragment: #F23
      type: double
      constantInitializer2: expression_22
      constantInitializer: expression_23
      getter: <testLibrary>::@getter::vDivide
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vFloorDivide
      reference: <testLibrary>::@topLevelVariable::vFloorDivide
      firstFragment: #F25
      type: int
      constantInitializer2: expression_24
      constantInitializer: expression_25
      getter: <testLibrary>::@getter::vFloorDivide
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vModulo
      reference: <testLibrary>::@topLevelVariable::vModulo
      firstFragment: #F27
      type: int
      constantInitializer2: expression_26
      constantInitializer: expression_27
      getter: <testLibrary>::@getter::vModulo
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vGreater
      reference: <testLibrary>::@topLevelVariable::vGreater
      firstFragment: #F29
      type: bool
      constantInitializer2: expression_28
      constantInitializer: expression_29
      getter: <testLibrary>::@getter::vGreater
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vGreaterEqual
      reference: <testLibrary>::@topLevelVariable::vGreaterEqual
      firstFragment: #F31
      type: bool
      constantInitializer2: expression_30
      constantInitializer: expression_31
      getter: <testLibrary>::@getter::vGreaterEqual
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vLess
      reference: <testLibrary>::@topLevelVariable::vLess
      firstFragment: #F33
      type: bool
      constantInitializer2: expression_32
      constantInitializer: expression_33
      getter: <testLibrary>::@getter::vLess
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vLessEqual
      reference: <testLibrary>::@topLevelVariable::vLessEqual
      firstFragment: #F35
      type: bool
      constantInitializer2: expression_34
      constantInitializer: expression_35
      getter: <testLibrary>::@getter::vLessEqual
  getters
    isOriginVariable isStatic vEqual
      reference: <testLibrary>::@getter::vEqual
      firstFragment: #F2
      returnType: bool
      variable: <testLibrary>::@topLevelVariable::vEqual
    isOriginVariable isStatic vAnd
      reference: <testLibrary>::@getter::vAnd
      firstFragment: #F4
      returnType: bool
      variable: <testLibrary>::@topLevelVariable::vAnd
    isOriginVariable isStatic vOr
      reference: <testLibrary>::@getter::vOr
      firstFragment: #F6
      returnType: bool
      variable: <testLibrary>::@topLevelVariable::vOr
    isOriginVariable isStatic vBitXor
      reference: <testLibrary>::@getter::vBitXor
      firstFragment: #F8
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vBitXor
    isOriginVariable isStatic vBitAnd
      reference: <testLibrary>::@getter::vBitAnd
      firstFragment: #F10
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vBitAnd
    isOriginVariable isStatic vBitOr
      reference: <testLibrary>::@getter::vBitOr
      firstFragment: #F12
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vBitOr
    isOriginVariable isStatic vBitShiftLeft
      reference: <testLibrary>::@getter::vBitShiftLeft
      firstFragment: #F14
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vBitShiftLeft
    isOriginVariable isStatic vBitShiftRight
      reference: <testLibrary>::@getter::vBitShiftRight
      firstFragment: #F16
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vBitShiftRight
    isOriginVariable isStatic vAdd
      reference: <testLibrary>::@getter::vAdd
      firstFragment: #F18
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vAdd
    isOriginVariable isStatic vSubtract
      reference: <testLibrary>::@getter::vSubtract
      firstFragment: #F20
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vSubtract
    isOriginVariable isStatic vMiltiply
      reference: <testLibrary>::@getter::vMiltiply
      firstFragment: #F22
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vMiltiply
    isOriginVariable isStatic vDivide
      reference: <testLibrary>::@getter::vDivide
      firstFragment: #F24
      returnType: double
      variable: <testLibrary>::@topLevelVariable::vDivide
    isOriginVariable isStatic vFloorDivide
      reference: <testLibrary>::@getter::vFloorDivide
      firstFragment: #F26
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vFloorDivide
    isOriginVariable isStatic vModulo
      reference: <testLibrary>::@getter::vModulo
      firstFragment: #F28
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vModulo
    isOriginVariable isStatic vGreater
      reference: <testLibrary>::@getter::vGreater
      firstFragment: #F30
      returnType: bool
      variable: <testLibrary>::@topLevelVariable::vGreater
    isOriginVariable isStatic vGreaterEqual
      reference: <testLibrary>::@getter::vGreaterEqual
      firstFragment: #F32
      returnType: bool
      variable: <testLibrary>::@topLevelVariable::vGreaterEqual
    isOriginVariable isStatic vLess
      reference: <testLibrary>::@getter::vLess
      firstFragment: #F34
      returnType: bool
      variable: <testLibrary>::@topLevelVariable::vLess
    isOriginVariable isStatic vLessEqual
      reference: <testLibrary>::@getter::vLessEqual
      firstFragment: #F36
      returnType: bool
      variable: <testLibrary>::@topLevelVariable::vLessEqual
''');
  }

  test_const_topLevel_binary_equal_combinedSignature() async {
    var library = await buildLibrary(r'''
abstract class I {
  bool operator ==(covariant I other);
}

class C implements I {
  const C();
}

const v = C() == C();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 isAbstract class I (nameOffset:15) (firstTokenOffset:0) (offset:15)
          element: <testLibrary>::@class::I
          constructors
            #F2 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:15)
              element: <testLibrary>::@class::I::@constructor::new
              typeName: I
          methods
            #F3 isAbstract isOriginDeclaration == (nameOffset:35) (firstTokenOffset:21) (offset:35)
              element: <testLibrary>::@class::I::@method::==
              formalParameters
                #F4 requiredPositional isExplicitlyCovariant isOriginDeclaration other (nameOffset:50) (firstTokenOffset:38) (offset:50)
                  element: <testLibrary>::@class::I::@method::==::@formalParameter::other
        #F5 class C (nameOffset:67) (firstTokenOffset:61) (offset:67)
          element: <testLibrary>::@class::C
          constructors
            #F6 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:86) (offset:92)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
              typeNameOffset: 92
      topLevelVariables
        #F7 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:106) (firstTokenOffset:106) (offset:106)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            BinaryOperatorInvocation
              leftOperand: TypeQualifiedConstructorInvocation
                constructorReference: ConstructorReference2
                  qualifier: ConstructorQualifier
                    name: C @110
                    element: <testLibrary>::@class::C
                    type: C
                  element: <testLibrary>::@class::C::@constructor::new
                argumentList: ArgumentList
                  leftParenthesis: ( @111
                  rightParenthesis: ) @112
                staticType: C
              operator: == @114
              rightOperand: TypeQualifiedConstructorInvocation
                constructorReference: ConstructorReference2
                  qualifier: ConstructorQualifier
                    name: C @117
                    element: <testLibrary>::@class::C
                    type: C
                  element: <testLibrary>::@class::C::@constructor::new
                argumentList: ArgumentList
                  leftParenthesis: ( @118
                  rightParenthesis: ) @119
                staticType: C
              binaryOperator: equal
              element: CombinedMethodElementImpl
                baseElement: dart:core::@class::Object::@method::==
                owner: <testLibrary>::@class::C
              staticType: bool
          constantInitializer: expression_1
            BinaryExpression
              leftOperand: InstanceCreationExpression
                constructorName: ConstructorName
                  type: NamedType
                    name: C @110
                    element: <testLibrary>::@class::C
                    type: C
                  element: <testLibrary>::@class::C::@constructor::new
                argumentList: ArgumentList
                  leftParenthesis: ( @111
                  rightParenthesis: ) @112
                staticType: C
              operator: == @114
              rightOperand: InstanceCreationExpression
                constructorName: ConstructorName
                  type: NamedType
                    name: C @117
                    element: <testLibrary>::@class::C
                    type: C
                  element: <testLibrary>::@class::C::@constructor::new
                argumentList: ArgumentList
                  leftParenthesis: ( @118
                  rightParenthesis: ) @119
                staticType: C
              element: CombinedMethodElementImpl
                baseElement: dart:core::@class::Object::@method::==
                owner: <testLibrary>::@class::C
              staticInvokeType: bool Function(Object)
              staticType: bool
          inducedGetter: #F8
      getters
        #F8 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:106)
          element: <testLibrary>::@getter::v
          inducingVariable: #F7
  classes
    isAbstract isSimplyBounded class I
      reference: <testLibrary>::@class::I
      firstFragment: #F1
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::I::@constructor::new
          firstFragment: #F2
      methods
        isOriginDeclaration ==
          reference: <testLibrary>::@class::I::@method::==
          firstFragment: #F3
          formalParameters
            #E0 requiredPositional isCovariant other
              firstFragment: #F4
              type: I
          returnType: bool
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F5
      interfaces
        I
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F6
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F7
      type: bool
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F8
      returnType: bool
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_topLevel_binary_equal_combinedSignature_generic() async {
    var library = await buildLibrary(r'''
abstract class I<T> {
  bool operator ==(covariant I<T> other);
}

class C<T> implements I<T> {
  const C();
}

const v = C<int>() == C<int>();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 isAbstract class I (nameOffset:15) (firstTokenOffset:0) (offset:15)
          element: <testLibrary>::@class::I
          typeParameters
            #F2 T (nameOffset:17) (firstTokenOffset:17) (offset:17)
              element: #E0 T
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:15)
              element: <testLibrary>::@class::I::@constructor::new
              typeName: I
          methods
            #F4 isAbstract isOriginDeclaration == (nameOffset:38) (firstTokenOffset:24) (offset:38)
              element: <testLibrary>::@class::I::@method::==
              formalParameters
                #F5 requiredPositional isExplicitlyCovariant isOriginDeclaration other (nameOffset:56) (firstTokenOffset:41) (offset:56)
                  element: <testLibrary>::@class::I::@method::==::@formalParameter::other
        #F6 class C (nameOffset:73) (firstTokenOffset:67) (offset:73)
          element: <testLibrary>::@class::C
          typeParameters
            #F7 T (nameOffset:75) (firstTokenOffset:75) (offset:75)
              element: #E1 T
          constructors
            #F8 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:98) (offset:104)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
              typeNameOffset: 104
      topLevelVariables
        #F9 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:118) (firstTokenOffset:118) (offset:118)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            BinaryOperatorInvocation
              leftOperand: TypeQualifiedConstructorInvocation
                constructorReference: ConstructorReference2
                  qualifier: ConstructorQualifier
                    name: C @122
                    typeArguments: TypeArgumentList
                      leftBracket: < @123
                      arguments
                        NamedType
                          name: int @124
                          element: dart:core::@class::int
                          type: int
                      rightBracket: > @127
                    element: <testLibrary>::@class::C
                    type: C<int>
                  element: SubstitutedConstructorElementImpl
                    baseElement: <testLibrary>::@class::C::@constructor::new
                    substitution: {T: int}
                argumentList: ArgumentList
                  leftParenthesis: ( @128
                  rightParenthesis: ) @129
                staticType: C<int>
              operator: == @131
              rightOperand: TypeQualifiedConstructorInvocation
                constructorReference: ConstructorReference2
                  qualifier: ConstructorQualifier
                    name: C @134
                    typeArguments: TypeArgumentList
                      leftBracket: < @135
                      arguments
                        NamedType
                          name: int @136
                          element: dart:core::@class::int
                          type: int
                      rightBracket: > @139
                    element: <testLibrary>::@class::C
                    type: C<int>
                  element: SubstitutedConstructorElementImpl
                    baseElement: <testLibrary>::@class::C::@constructor::new
                    substitution: {T: int}
                argumentList: ArgumentList
                  leftParenthesis: ( @140
                  rightParenthesis: ) @141
                staticType: C<int>
              binaryOperator: equal
              element: CombinedMethodElementImpl
                baseElement: dart:core::@class::Object::@method::==
                owner: <testLibrary>::@class::C
                substitution: {T: int}
              staticType: bool
          constantInitializer: expression_1
            BinaryExpression
              leftOperand: InstanceCreationExpression
                constructorName: ConstructorName
                  type: NamedType
                    name: C @122
                    typeArguments: TypeArgumentList
                      leftBracket: < @123
                      arguments
                        NamedType
                          name: int @124
                          element: dart:core::@class::int
                          type: int
                      rightBracket: > @127
                    element: <testLibrary>::@class::C
                    type: C<int>
                  element: SubstitutedConstructorElementImpl
                    baseElement: <testLibrary>::@class::C::@constructor::new
                    substitution: {T: int}
                argumentList: ArgumentList
                  leftParenthesis: ( @128
                  rightParenthesis: ) @129
                staticType: C<int>
              operator: == @131
              rightOperand: InstanceCreationExpression
                constructorName: ConstructorName
                  type: NamedType
                    name: C @134
                    typeArguments: TypeArgumentList
                      leftBracket: < @135
                      arguments
                        NamedType
                          name: int @136
                          element: dart:core::@class::int
                          type: int
                      rightBracket: > @139
                    element: <testLibrary>::@class::C
                    type: C<int>
                  element: SubstitutedConstructorElementImpl
                    baseElement: <testLibrary>::@class::C::@constructor::new
                    substitution: {T: int}
                argumentList: ArgumentList
                  leftParenthesis: ( @140
                  rightParenthesis: ) @141
                staticType: C<int>
              element: CombinedMethodElementImpl
                baseElement: dart:core::@class::Object::@method::==
                owner: <testLibrary>::@class::C
                substitution: {T: int}
              staticInvokeType: bool Function(Object)
              staticType: bool
          inducedGetter: #F10
      getters
        #F10 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:118)
          element: <testLibrary>::@getter::v
          inducingVariable: #F9
  classes
    isAbstract isSimplyBounded class I
      reference: <testLibrary>::@class::I
      firstFragment: #F1
      typeParameters
        #E0 T
          firstFragment: #F2
      constructors
        hasEnclosingTypeParameterReference isOriginImplicitDefault new
          reference: <testLibrary>::@class::I::@constructor::new
          firstFragment: #F3
      methods
        hasEnclosingTypeParameterReference isOriginDeclaration ==
          reference: <testLibrary>::@class::I::@method::==
          firstFragment: #F4
          formalParameters
            #E2 requiredPositional isCovariant other
              firstFragment: #F5
              type: I<T>
          returnType: bool
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F6
      typeParameters
        #E1 T
          firstFragment: #F7
      interfaces
        I<T>
      constructors
        hasEnclosingTypeParameterReference isConst isOriginDeclaration new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F8
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F9
      type: bool
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F10
      returnType: bool
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_topLevel_conditional() async {
    var library = await buildLibrary(r'''
const vConditional = (1 == 2) ? 11 : 22;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vConditional (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::vConditional
          constantInitializer2: expression_0
            ConditionalExpression
              condition2: ParenthesizedExpression
                leftParenthesis: ( @21
                expression2: BinaryOperatorInvocation
                  leftOperand: IntegerLiteral
                    literal: 1 @22
                    staticType: int
                  operator: == @24
                  rightOperand: IntegerLiteral
                    literal: 2 @27
                    staticType: int
                  binaryOperator: equal
                  element: dart:core::@class::num::@method::==
                  staticType: bool
                expression(v1): BinaryExpression
                  leftOperand: IntegerLiteral
                    literal: 1 @22
                    staticType: int
                  operator: == @24
                  rightOperand: IntegerLiteral
                    literal: 2 @27
                    staticType: int
                  element: dart:core::@class::num::@method::==
                  staticInvokeType: bool Function(Object)
                  staticType: bool
                rightParenthesis: ) @28
                staticType: bool
              question: ? @30
              thenExpression2: IntegerLiteral
                literal: 11 @32
                staticType: int
              colon: : @35
              elseExpression2: IntegerLiteral
                literal: 22 @37
                staticType: int
              staticType: int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic vConditional (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::vConditional
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vConditional
      reference: <testLibrary>::@topLevelVariable::vConditional
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::vConditional
  getters
    isOriginVariable isStatic vConditional
      reference: <testLibrary>::@getter::vConditional
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vConditional
''');
  }

  test_const_topLevel_doubleLiteral() async {
    var library = await buildLibrary(r'''
const a = 0.5;
const b = .5;
const c = 1.50;
const d = 1_000.25;
const e = 1e3;
const f = 2E-10;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            DoubleLiteral
              literal: 0.5 @10
              staticType: double
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:21) (firstTokenOffset:21) (offset:21)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_1
            DoubleLiteral
              literal: .5 @25
              staticType: double
          inducedGetter: #F4
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic c (nameOffset:35) (firstTokenOffset:35) (offset:35)
          element: <testLibrary>::@topLevelVariable::c
          constantInitializer2: expression_2
            DoubleLiteral
              literal: 1.50 @39
              staticType: double
          inducedGetter: #F6
        #F7 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic d (nameOffset:51) (firstTokenOffset:51) (offset:51)
          element: <testLibrary>::@topLevelVariable::d
          constantInitializer2: expression_3
            DoubleLiteral
              literal: 1_000.25 @55
              staticType: double
          inducedGetter: #F8
        #F9 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic e (nameOffset:71) (firstTokenOffset:71) (offset:71)
          element: <testLibrary>::@topLevelVariable::e
          constantInitializer2: expression_4
            DoubleLiteral
              literal: 1e3 @75
              staticType: double
          inducedGetter: #F10
        #F11 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic f (nameOffset:86) (firstTokenOffset:86) (offset:86)
          element: <testLibrary>::@topLevelVariable::f
          constantInitializer2: expression_5
            DoubleLiteral
              literal: 2E-10 @90
              staticType: double
          inducedGetter: #F12
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:21)
          element: <testLibrary>::@getter::b
          inducingVariable: #F3
        #F6 isComplete isOriginVariable isStatic c (nameOffset:<null>) (firstTokenOffset:<null>) (offset:35)
          element: <testLibrary>::@getter::c
          inducingVariable: #F5
        #F8 isComplete isOriginVariable isStatic d (nameOffset:<null>) (firstTokenOffset:<null>) (offset:51)
          element: <testLibrary>::@getter::d
          inducingVariable: #F7
        #F10 isComplete isOriginVariable isStatic e (nameOffset:<null>) (firstTokenOffset:<null>) (offset:71)
          element: <testLibrary>::@getter::e
          inducingVariable: #F9
        #F12 isComplete isOriginVariable isStatic f (nameOffset:<null>) (firstTokenOffset:<null>) (offset:86)
          element: <testLibrary>::@getter::f
          inducingVariable: #F11
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: double
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F3
      type: double
      constantInitializer2: expression_1
      getter: <testLibrary>::@getter::b
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer c
      reference: <testLibrary>::@topLevelVariable::c
      firstFragment: #F5
      type: double
      constantInitializer2: expression_2
      getter: <testLibrary>::@getter::c
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer d
      reference: <testLibrary>::@topLevelVariable::d
      firstFragment: #F7
      type: double
      constantInitializer2: expression_3
      getter: <testLibrary>::@getter::d
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer e
      reference: <testLibrary>::@topLevelVariable::e
      firstFragment: #F9
      type: double
      constantInitializer2: expression_4
      getter: <testLibrary>::@getter::e
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer f
      reference: <testLibrary>::@topLevelVariable::f
      firstFragment: #F11
      type: double
      constantInitializer2: expression_5
      getter: <testLibrary>::@getter::f
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: double
      variable: <testLibrary>::@topLevelVariable::a
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F4
      returnType: double
      variable: <testLibrary>::@topLevelVariable::b
    isOriginVariable isStatic c
      reference: <testLibrary>::@getter::c
      firstFragment: #F6
      returnType: double
      variable: <testLibrary>::@topLevelVariable::c
    isOriginVariable isStatic d
      reference: <testLibrary>::@getter::d
      firstFragment: #F8
      returnType: double
      variable: <testLibrary>::@topLevelVariable::d
    isOriginVariable isStatic e
      reference: <testLibrary>::@getter::e
      firstFragment: #F10
      returnType: double
      variable: <testLibrary>::@topLevelVariable::e
    isOriginVariable isStatic f
      reference: <testLibrary>::@getter::f
      firstFragment: #F12
      returnType: double
      variable: <testLibrary>::@topLevelVariable::f
''');
  }

  test_const_topLevel_identical() async {
    var library = await buildLibrary(r'''
const vIdentical = (1 == 2) ? 11 : 22;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vIdentical (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::vIdentical
          constantInitializer2: expression_0
            ConditionalExpression
              condition2: ParenthesizedExpression
                leftParenthesis: ( @19
                expression2: BinaryOperatorInvocation
                  leftOperand: IntegerLiteral
                    literal: 1 @20
                    staticType: int
                  operator: == @22
                  rightOperand: IntegerLiteral
                    literal: 2 @25
                    staticType: int
                  binaryOperator: equal
                  element: dart:core::@class::num::@method::==
                  staticType: bool
                expression(v1): BinaryExpression
                  leftOperand: IntegerLiteral
                    literal: 1 @20
                    staticType: int
                  operator: == @22
                  rightOperand: IntegerLiteral
                    literal: 2 @25
                    staticType: int
                  element: dart:core::@class::num::@method::==
                  staticInvokeType: bool Function(Object)
                  staticType: bool
                rightParenthesis: ) @26
                staticType: bool
              question: ? @28
              thenExpression2: IntegerLiteral
                literal: 11 @30
                staticType: int
              colon: : @33
              elseExpression2: IntegerLiteral
                literal: 22 @35
                staticType: int
              staticType: int
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic vIdentical (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::vIdentical
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vIdentical
      reference: <testLibrary>::@topLevelVariable::vIdentical
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::vIdentical
  getters
    isOriginVariable isStatic vIdentical
      reference: <testLibrary>::@getter::vIdentical
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vIdentical
''');
  }

  test_const_topLevel_ifNull() async {
    var library = await buildLibrary(r'''
const vIfNull = 1 ?? 2.0;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vIfNull (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::vIfNull
          constantInitializer2: expression_0
            IfNull
              leftOperand: IntegerLiteral
                literal: 1 @16
                staticType: int
              operator: ?? @18
              rightOperand: DoubleLiteral
                literal: 2.0 @21
                staticType: double
              staticType: num
          constantInitializer: expression_1
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @16
                staticType: int
              operator: ?? @18
              rightOperand: DoubleLiteral
                literal: 2.0 @21
                staticType: double
              element: <null>
              staticInvokeType: null
              staticType: num
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic vIfNull (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::vIfNull
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vIfNull
      reference: <testLibrary>::@topLevelVariable::vIfNull
      firstFragment: #F1
      type: num
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::vIfNull
  getters
    isOriginVariable isStatic vIfNull
      reference: <testLibrary>::@getter::vIfNull
      firstFragment: #F2
      returnType: num
      variable: <testLibrary>::@topLevelVariable::vIfNull
''');
  }

  test_const_topLevel_importPrefixed_inNestedPart() async {
    newFile('$testPackageLibPath/a.dart', r'''
part of 'test.dart';
part 'b.dart';
''');

    newFile('$testPackageLibPath/b.dart', r'''
part of 'a.dart';
const v = m.pi;
''');

    var library = await buildLibrary(r'''
import 'dart:math' as m;
part 'a.dart';
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      nextFragment: #F1
      libraryImports
        dart:math as m (nameOffset:22) (firstTokenOffset:<null>) (offset:22)
      prefixes
        <testLibraryFragment>::@prefix::m
          fragments: @22
      parts
        part_0
          uri: package:test/a.dart
          partKeywordOffset: 25
          unit: #F1
    #F1 package:test/a.dart
      element: <testLibrary>
      enclosingFragment: #F0
      previousFragment: #F0
      nextFragment: #F2
      parts
        part_1
          uri: package:test/b.dart
          partKeywordOffset: 21
          unit: #F2
    #F2 package:test/b.dart
      element: <testLibrary>
      enclosingFragment: #F1
      previousFragment: #F1
      topLevelVariables
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:24) (firstTokenOffset:24) (offset:24)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            ImportPrefixedNameExpression
              importPrefix: ImportPrefixReference
                name: m @28
                period: . @29
                element: <testLibraryFragment>::@prefix::m
              name: pi @30
              resolution: GetterInvocationResolution
                element: dart:math::@getter::pi
                type: double
              staticType: double
          constantInitializer: expression_1
            PrefixedIdentifier
              prefix: SimpleIdentifier
                token: m @28
                element: <testLibraryFragment>::@prefix::m
                staticType: null
              period: . @29
              identifier: SimpleIdentifier
                token: pi @30
                element: dart:math::@getter::pi
                staticType: double
              element: dart:math::@getter::pi
              staticType: double
          inducedGetter: #F4
      getters
        #F4 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:24)
          element: <testLibrary>::@getter::v
          inducingVariable: #F3
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F3
      type: double
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F4
      returnType: double
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_topLevel_importPrefixed_inPart() async {
    newFile('$testPackageLibPath/a.dart', r'''
part of 'test.dart';
const v = m.pi;
''');

    var library = await buildLibrary(r'''
import 'dart:math' as m;
part 'a.dart';
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      nextFragment: #F1
      libraryImports
        dart:math as m (nameOffset:22) (firstTokenOffset:<null>) (offset:22)
      prefixes
        <testLibraryFragment>::@prefix::m
          fragments: @22
      parts
        part_0
          uri: package:test/a.dart
          partKeywordOffset: 25
          unit: #F1
    #F1 package:test/a.dart
      element: <testLibrary>
      enclosingFragment: #F0
      previousFragment: #F0
      topLevelVariables
        #F2 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:27) (firstTokenOffset:27) (offset:27)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            ImportPrefixedNameExpression
              importPrefix: ImportPrefixReference
                name: m @31
                period: . @32
                element: <testLibraryFragment>::@prefix::m
              name: pi @33
              resolution: GetterInvocationResolution
                element: dart:math::@getter::pi
                type: double
              staticType: double
          constantInitializer: expression_1
            PrefixedIdentifier
              prefix: SimpleIdentifier
                token: m @31
                element: <testLibraryFragment>::@prefix::m
                staticType: null
              period: . @32
              identifier: SimpleIdentifier
                token: pi @33
                element: dart:math::@getter::pi
                staticType: double
              element: dart:math::@getter::pi
              staticType: double
          inducedGetter: #F3
      getters
        #F3 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:27)
          element: <testLibrary>::@getter::v
          inducingVariable: #F2
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F2
      type: double
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F3
      returnType: double
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_topLevel_importPrefixed_inPart_importInPart() async {
    newFile('$testPackageLibPath/a.dart', r'''
part of 'test.dart';
import 'dart:math' as m;
const v = m.pi;
''');

    var library = await buildLibrary(r'''
part 'a.dart';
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
    #F1 package:test/a.dart
      element: <testLibrary>
      enclosingFragment: #F0
      previousFragment: #F0
      libraryImports
        dart:math as m (nameOffset:43) (firstTokenOffset:<null>) (offset:43)
      prefixes
        <testLibrary>::@fragment::package:test/a.dart::@prefix::m
          fragments: @43
      topLevelVariables
        #F2 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:52) (firstTokenOffset:52) (offset:52)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            ImportPrefixedNameExpression
              importPrefix: ImportPrefixReference
                name: m @56
                period: . @57
                element: <testLibrary>::@fragment::package:test/a.dart::@prefix::m
              name: pi @58
              resolution: GetterInvocationResolution
                element: dart:math::@getter::pi
                type: double
              staticType: double
          constantInitializer: expression_1
            PrefixedIdentifier
              prefix: SimpleIdentifier
                token: m @56
                element: <testLibrary>::@fragment::package:test/a.dart::@prefix::m
                staticType: null
              period: . @57
              identifier: SimpleIdentifier
                token: pi @58
                element: dart:math::@getter::pi
                staticType: double
              element: dart:math::@getter::pi
              staticType: double
          inducedGetter: #F3
      getters
        #F3 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:52)
          element: <testLibrary>::@getter::v
          inducingVariable: #F2
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F2
      type: double
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F3
      returnType: double
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_topLevel_instanceGetter_combinedSignature() async {
    var library = await buildLibrary(r'''
abstract class A {
  Future<void> get foo;
}

abstract class B {
  Future<dynamic> get foo;
}

abstract class X implements A, B {}

class D implements X {
  const D();
  Future<Object?> get foo => throw 0;
}

const X x = D();
const v = x.foo;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 isAbstract class A (nameOffset:15) (firstTokenOffset:0) (offset:15)
          element: <testLibrary>::@class::A
          fields
            #F2 isOriginGetterSetter foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:15)
              element: <testLibrary>::@class::A::@field::foo
          constructors
            #F3 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:15)
              element: <testLibrary>::@class::A::@constructor::new
              typeName: A
          getters
            #F4 isAbstract isOriginDeclaration foo (nameOffset:38) (firstTokenOffset:21) (offset:38)
              element: <testLibrary>::@class::A::@getter::foo
        #F5 isAbstract class B (nameOffset:61) (firstTokenOffset:46) (offset:61)
          element: <testLibrary>::@class::B
          fields
            #F6 isOriginGetterSetter foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:61)
              element: <testLibrary>::@class::B::@field::foo
          constructors
            #F7 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:61)
              element: <testLibrary>::@class::B::@constructor::new
              typeName: B
          getters
            #F8 isAbstract isOriginDeclaration foo (nameOffset:87) (firstTokenOffset:67) (offset:87)
              element: <testLibrary>::@class::B::@getter::foo
        #F9 isAbstract class X (nameOffset:110) (firstTokenOffset:95) (offset:110)
          element: <testLibrary>::@class::X
          constructors
            #F10 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:110)
              element: <testLibrary>::@class::X::@constructor::new
              typeName: X
        #F11 class D (nameOffset:138) (firstTokenOffset:132) (offset:138)
          element: <testLibrary>::@class::D
          fields
            #F12 isOriginGetterSetter foo (nameOffset:<null>) (firstTokenOffset:<null>) (offset:138)
              element: <testLibrary>::@class::D::@field::foo
          constructors
            #F13 isConst isOriginDeclaration new (nameOffset:<null>) (firstTokenOffset:157) (offset:163)
              element: <testLibrary>::@class::D::@constructor::new
              typeName: D
              typeNameOffset: 163
          getters
            #F14 isComplete isOriginDeclaration foo (nameOffset:190) (firstTokenOffset:170) (offset:190)
              element: <testLibrary>::@class::D::@getter::foo
      topLevelVariables
        #F15 hasInitializer isConst isOriginDeclaration isStatic x (nameOffset:217) (firstTokenOffset:217) (offset:217)
          element: <testLibrary>::@topLevelVariable::x
          constantInitializer2: expression_0
            TypeQualifiedConstructorInvocation
              constructorReference: ConstructorReference2
                qualifier: ConstructorQualifier
                  name: D @221
                  element: <testLibrary>::@class::D
                  type: D
                element: <testLibrary>::@class::D::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: ( @222
                rightParenthesis: ) @223
              staticType: D
          constantInitializer: expression_1
            InstanceCreationExpression
              constructorName: ConstructorName
                type: NamedType
                  name: D @221
                  element: <testLibrary>::@class::D
                  type: D
                element: <testLibrary>::@class::D::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: ( @222
                rightParenthesis: ) @223
              staticType: D
          inducedGetter: #F16
        #F17 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:232) (firstTokenOffset:232) (offset:232)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_2
            ReceiverPropertyExtraction
              receiver: UnqualifiedNameExpression
                name: x @236
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@getter::x
                  type: X
                staticType: X
              operator: . @237
              name: foo @238
              resolution: GetterInvocationResolution
                element: CombinedGetterElementImpl
                  baseElement: <testLibrary>::@class::A::@getter::foo
                  owner: <testLibrary>::@class::X
                type: Future<Object?>
              staticType: Future<Object?>
          constantInitializer: expression_3
            PrefixedIdentifier
              prefix: SimpleIdentifier
                token: x @236
                element: <testLibrary>::@getter::x
                staticType: X
              period: . @237
              identifier: SimpleIdentifier
                token: foo @238
                element: CombinedGetterElementImpl
                  baseElement: <testLibrary>::@class::A::@getter::foo
                  owner: <testLibrary>::@class::X
                staticType: Future<Object?>
              element: CombinedGetterElementImpl
                baseElement: <testLibrary>::@class::A::@getter::foo
                owner: <testLibrary>::@class::X
              staticType: Future<Object?>
          inducedGetter: #F18
      getters
        #F16 isComplete isOriginVariable isStatic x (nameOffset:<null>) (firstTokenOffset:<null>) (offset:217)
          element: <testLibrary>::@getter::x
          inducingVariable: #F15
        #F18 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:232)
          element: <testLibrary>::@getter::v
          inducingVariable: #F17
  classes
    isAbstract isSimplyBounded class A
      reference: <testLibrary>::@class::A
      firstFragment: #F1
      fields
        isOriginGetterSetter foo
          reference: <testLibrary>::@class::A::@field::foo
          firstFragment: #F2
          type: Future<void>
          getter: <testLibrary>::@class::A::@getter::foo
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::A::@constructor::new
          firstFragment: #F3
      getters
        isOriginDeclaration foo
          reference: <testLibrary>::@class::A::@getter::foo
          firstFragment: #F4
          returnType: Future<void>
          variable: <testLibrary>::@class::A::@field::foo
    isAbstract isSimplyBounded class B
      reference: <testLibrary>::@class::B
      firstFragment: #F5
      fields
        isOriginGetterSetter foo
          reference: <testLibrary>::@class::B::@field::foo
          firstFragment: #F6
          type: Future<dynamic>
          getter: <testLibrary>::@class::B::@getter::foo
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::B::@constructor::new
          firstFragment: #F7
      getters
        isOriginDeclaration foo
          reference: <testLibrary>::@class::B::@getter::foo
          firstFragment: #F8
          returnType: Future<dynamic>
          variable: <testLibrary>::@class::B::@field::foo
    isAbstract isSimplyBounded class X
      reference: <testLibrary>::@class::X
      firstFragment: #F9
      interfaces
        A
        B
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::X::@constructor::new
          firstFragment: #F10
    isSimplyBounded class D
      reference: <testLibrary>::@class::D
      firstFragment: #F11
      interfaces
        X
      fields
        isOriginGetterSetter foo
          reference: <testLibrary>::@class::D::@field::foo
          firstFragment: #F12
          type: Future<Object?>
          getter: <testLibrary>::@class::D::@getter::foo
      constructors
        isConst isOriginDeclaration new
          reference: <testLibrary>::@class::D::@constructor::new
          firstFragment: #F13
      getters
        isOriginDeclaration foo
          reference: <testLibrary>::@class::D::@getter::foo
          firstFragment: #F14
          returnType: Future<Object?>
          variable: <testLibrary>::@class::D::@field::foo
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic x
      reference: <testLibrary>::@topLevelVariable::x
      firstFragment: #F15
      type: X
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::x
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F17
      type: Future<Object?>
      constantInitializer2: expression_2
      constantInitializer: expression_3
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic x
      reference: <testLibrary>::@getter::x
      firstFragment: #F16
      returnType: X
      variable: <testLibrary>::@topLevelVariable::x
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F18
      returnType: Future<Object?>
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_topLevel_literal() async {
    var library = await buildLibrary(r'''
const vNull = null;
const vBoolFalse = false;
const vBoolTrue = true;
const vIntPositive = 1;
const vIntNegative = -2;
const vIntLong1 = 0x7FFFFFFFFFFFFFFF;
const vIntLong2 = 0xFFFFFFFFFFFFFFFF;
const vIntLong3 = 0x8000000000000000;
const vDouble = 2.3;
const vString = 'abc';
const vStringConcat =
    'aaa'
    'bbb';
const vStringInterpolation = 'aaa ${true} ${42} bbb';
const vSymbol = #aaa.bbb.ccc;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vNull (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::vNull
          constantInitializer2: expression_0
            NullLiteral
              literal: null @14
              staticType: Null
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vBoolFalse (nameOffset:26) (firstTokenOffset:26) (offset:26)
          element: <testLibrary>::@topLevelVariable::vBoolFalse
          constantInitializer2: expression_1
            BooleanLiteral
              literal: false @39
              staticType: bool
          inducedGetter: #F4
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vBoolTrue (nameOffset:52) (firstTokenOffset:52) (offset:52)
          element: <testLibrary>::@topLevelVariable::vBoolTrue
          constantInitializer2: expression_2
            BooleanLiteral
              literal: true @64
              staticType: bool
          inducedGetter: #F6
        #F7 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vIntPositive (nameOffset:76) (firstTokenOffset:76) (offset:76)
          element: <testLibrary>::@topLevelVariable::vIntPositive
          constantInitializer2: expression_3
            IntegerLiteral
              literal: 1 @91
              staticType: int
          inducedGetter: #F8
        #F9 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vIntNegative (nameOffset:100) (firstTokenOffset:100) (offset:100)
          element: <testLibrary>::@topLevelVariable::vIntNegative
          constantInitializer2: expression_4
            UnaryOperatorInvocation
              operator: - @115
              operand: IntegerLiteral
                literal: 2 @116
                staticType: int
              unaryOperator: negate
              element: dart:core::@class::int::@method::unary-
              staticType: int
          constantInitializer: expression_5
            PrefixExpression
              operator: - @115
              operand: IntegerLiteral
                literal: 2 @116
                staticType: int
              element: dart:core::@class::int::@method::unary-
              staticType: int
          inducedGetter: #F10
        #F11 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vIntLong1 (nameOffset:125) (firstTokenOffset:125) (offset:125)
          element: <testLibrary>::@topLevelVariable::vIntLong1
          constantInitializer2: expression_6
            IntegerLiteral
              literal: 0x7FFFFFFFFFFFFFFF @137
              staticType: int
          inducedGetter: #F12
        #F13 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vIntLong2 (nameOffset:163) (firstTokenOffset:163) (offset:163)
          element: <testLibrary>::@topLevelVariable::vIntLong2
          constantInitializer2: expression_7
            IntegerLiteral
              literal: 0xFFFFFFFFFFFFFFFF @175
              staticType: int
          inducedGetter: #F14
        #F15 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vIntLong3 (nameOffset:201) (firstTokenOffset:201) (offset:201)
          element: <testLibrary>::@topLevelVariable::vIntLong3
          constantInitializer2: expression_8
            IntegerLiteral
              literal: 0x8000000000000000 @213
              staticType: int
          inducedGetter: #F16
        #F17 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vDouble (nameOffset:239) (firstTokenOffset:239) (offset:239)
          element: <testLibrary>::@topLevelVariable::vDouble
          constantInitializer2: expression_9
            DoubleLiteral
              literal: 2.3 @249
              staticType: double
          inducedGetter: #F18
        #F19 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vString (nameOffset:260) (firstTokenOffset:260) (offset:260)
          element: <testLibrary>::@topLevelVariable::vString
          constantInitializer2: expression_10
            SimpleStringLiteral
              literal: 'abc' @270
          inducedGetter: #F20
        #F21 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vStringConcat (nameOffset:283) (firstTokenOffset:283) (offset:283)
          element: <testLibrary>::@topLevelVariable::vStringConcat
          constantInitializer2: expression_11
            AdjacentStrings
              strings
                SimpleStringLiteral
                  literal: 'aaa' @303
                SimpleStringLiteral
                  literal: 'bbb' @313
              staticType: String
              stringValue: aaabbb
          inducedGetter: #F22
        #F23 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vStringInterpolation (nameOffset:326) (firstTokenOffset:326) (offset:326)
          element: <testLibrary>::@topLevelVariable::vStringInterpolation
          constantInitializer2: expression_12
            StringInterpolation
              elements
                InterpolationString
                  contents: 'aaa  @349
                InterpolationExpression
                  leftBracket: ${ @354
                  expression2: BooleanLiteral
                    literal: true @356
                    staticType: bool
                  rightBracket: } @360
                InterpolationString
                  contents:   @361
                InterpolationExpression
                  leftBracket: ${ @362
                  expression2: IntegerLiteral
                    literal: 42 @364
                    staticType: int
                  rightBracket: } @366
                InterpolationString
                  contents:  bbb' @367
              staticType: String
              stringValue: null
          inducedGetter: #F24
        #F25 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vSymbol (nameOffset:380) (firstTokenOffset:380) (offset:380)
          element: <testLibrary>::@topLevelVariable::vSymbol
          constantInitializer2: expression_13
            SymbolLiteral
              poundSign: # @390
              components
                aaa @391
                bbb @395
                ccc @399
          inducedGetter: #F26
      getters
        #F2 isComplete isOriginVariable isStatic vNull (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::vNull
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic vBoolFalse (nameOffset:<null>) (firstTokenOffset:<null>) (offset:26)
          element: <testLibrary>::@getter::vBoolFalse
          inducingVariable: #F3
        #F6 isComplete isOriginVariable isStatic vBoolTrue (nameOffset:<null>) (firstTokenOffset:<null>) (offset:52)
          element: <testLibrary>::@getter::vBoolTrue
          inducingVariable: #F5
        #F8 isComplete isOriginVariable isStatic vIntPositive (nameOffset:<null>) (firstTokenOffset:<null>) (offset:76)
          element: <testLibrary>::@getter::vIntPositive
          inducingVariable: #F7
        #F10 isComplete isOriginVariable isStatic vIntNegative (nameOffset:<null>) (firstTokenOffset:<null>) (offset:100)
          element: <testLibrary>::@getter::vIntNegative
          inducingVariable: #F9
        #F12 isComplete isOriginVariable isStatic vIntLong1 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:125)
          element: <testLibrary>::@getter::vIntLong1
          inducingVariable: #F11
        #F14 isComplete isOriginVariable isStatic vIntLong2 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:163)
          element: <testLibrary>::@getter::vIntLong2
          inducingVariable: #F13
        #F16 isComplete isOriginVariable isStatic vIntLong3 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:201)
          element: <testLibrary>::@getter::vIntLong3
          inducingVariable: #F15
        #F18 isComplete isOriginVariable isStatic vDouble (nameOffset:<null>) (firstTokenOffset:<null>) (offset:239)
          element: <testLibrary>::@getter::vDouble
          inducingVariable: #F17
        #F20 isComplete isOriginVariable isStatic vString (nameOffset:<null>) (firstTokenOffset:<null>) (offset:260)
          element: <testLibrary>::@getter::vString
          inducingVariable: #F19
        #F22 isComplete isOriginVariable isStatic vStringConcat (nameOffset:<null>) (firstTokenOffset:<null>) (offset:283)
          element: <testLibrary>::@getter::vStringConcat
          inducingVariable: #F21
        #F24 isComplete isOriginVariable isStatic vStringInterpolation (nameOffset:<null>) (firstTokenOffset:<null>) (offset:326)
          element: <testLibrary>::@getter::vStringInterpolation
          inducingVariable: #F23
        #F26 isComplete isOriginVariable isStatic vSymbol (nameOffset:<null>) (firstTokenOffset:<null>) (offset:380)
          element: <testLibrary>::@getter::vSymbol
          inducingVariable: #F25
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vNull
      reference: <testLibrary>::@topLevelVariable::vNull
      firstFragment: #F1
      type: dynamic
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::vNull
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vBoolFalse
      reference: <testLibrary>::@topLevelVariable::vBoolFalse
      firstFragment: #F3
      type: bool
      constantInitializer2: expression_1
      getter: <testLibrary>::@getter::vBoolFalse
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vBoolTrue
      reference: <testLibrary>::@topLevelVariable::vBoolTrue
      firstFragment: #F5
      type: bool
      constantInitializer2: expression_2
      getter: <testLibrary>::@getter::vBoolTrue
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vIntPositive
      reference: <testLibrary>::@topLevelVariable::vIntPositive
      firstFragment: #F7
      type: int
      constantInitializer2: expression_3
      getter: <testLibrary>::@getter::vIntPositive
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vIntNegative
      reference: <testLibrary>::@topLevelVariable::vIntNegative
      firstFragment: #F9
      type: int
      constantInitializer2: expression_4
      constantInitializer: expression_5
      getter: <testLibrary>::@getter::vIntNegative
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vIntLong1
      reference: <testLibrary>::@topLevelVariable::vIntLong1
      firstFragment: #F11
      type: int
      constantInitializer2: expression_6
      getter: <testLibrary>::@getter::vIntLong1
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vIntLong2
      reference: <testLibrary>::@topLevelVariable::vIntLong2
      firstFragment: #F13
      type: int
      constantInitializer2: expression_7
      getter: <testLibrary>::@getter::vIntLong2
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vIntLong3
      reference: <testLibrary>::@topLevelVariable::vIntLong3
      firstFragment: #F15
      type: int
      constantInitializer2: expression_8
      getter: <testLibrary>::@getter::vIntLong3
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vDouble
      reference: <testLibrary>::@topLevelVariable::vDouble
      firstFragment: #F17
      type: double
      constantInitializer2: expression_9
      getter: <testLibrary>::@getter::vDouble
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vString
      reference: <testLibrary>::@topLevelVariable::vString
      firstFragment: #F19
      type: String
      constantInitializer2: expression_10
      getter: <testLibrary>::@getter::vString
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vStringConcat
      reference: <testLibrary>::@topLevelVariable::vStringConcat
      firstFragment: #F21
      type: String
      constantInitializer2: expression_11
      getter: <testLibrary>::@getter::vStringConcat
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vStringInterpolation
      reference: <testLibrary>::@topLevelVariable::vStringInterpolation
      firstFragment: #F23
      type: String
      constantInitializer2: expression_12
      getter: <testLibrary>::@getter::vStringInterpolation
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vSymbol
      reference: <testLibrary>::@topLevelVariable::vSymbol
      firstFragment: #F25
      type: Symbol
      constantInitializer2: expression_13
      getter: <testLibrary>::@getter::vSymbol
  getters
    isOriginVariable isStatic vNull
      reference: <testLibrary>::@getter::vNull
      firstFragment: #F2
      returnType: dynamic
      variable: <testLibrary>::@topLevelVariable::vNull
    isOriginVariable isStatic vBoolFalse
      reference: <testLibrary>::@getter::vBoolFalse
      firstFragment: #F4
      returnType: bool
      variable: <testLibrary>::@topLevelVariable::vBoolFalse
    isOriginVariable isStatic vBoolTrue
      reference: <testLibrary>::@getter::vBoolTrue
      firstFragment: #F6
      returnType: bool
      variable: <testLibrary>::@topLevelVariable::vBoolTrue
    isOriginVariable isStatic vIntPositive
      reference: <testLibrary>::@getter::vIntPositive
      firstFragment: #F8
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vIntPositive
    isOriginVariable isStatic vIntNegative
      reference: <testLibrary>::@getter::vIntNegative
      firstFragment: #F10
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vIntNegative
    isOriginVariable isStatic vIntLong1
      reference: <testLibrary>::@getter::vIntLong1
      firstFragment: #F12
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vIntLong1
    isOriginVariable isStatic vIntLong2
      reference: <testLibrary>::@getter::vIntLong2
      firstFragment: #F14
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vIntLong2
    isOriginVariable isStatic vIntLong3
      reference: <testLibrary>::@getter::vIntLong3
      firstFragment: #F16
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vIntLong3
    isOriginVariable isStatic vDouble
      reference: <testLibrary>::@getter::vDouble
      firstFragment: #F18
      returnType: double
      variable: <testLibrary>::@topLevelVariable::vDouble
    isOriginVariable isStatic vString
      reference: <testLibrary>::@getter::vString
      firstFragment: #F20
      returnType: String
      variable: <testLibrary>::@topLevelVariable::vString
    isOriginVariable isStatic vStringConcat
      reference: <testLibrary>::@getter::vStringConcat
      firstFragment: #F22
      returnType: String
      variable: <testLibrary>::@topLevelVariable::vStringConcat
    isOriginVariable isStatic vStringInterpolation
      reference: <testLibrary>::@getter::vStringInterpolation
      firstFragment: #F24
      returnType: String
      variable: <testLibrary>::@topLevelVariable::vStringInterpolation
    isOriginVariable isStatic vSymbol
      reference: <testLibrary>::@getter::vSymbol
      firstFragment: #F26
      returnType: Symbol
      variable: <testLibrary>::@topLevelVariable::vSymbol
''');
  }

  test_const_topLevel_methodInvocation_questionPeriod() async {
    var library = await buildLibrary(r'''
const int? a = 0;
const b = a?.toString();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:11) (firstTokenOffset:11) (offset:11)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            IntegerLiteral
              literal: 0 @15
              staticType: int
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:24) (firstTokenOffset:24) (offset:24)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_1
            ReceiverMethodInvocation
              receiver: UnqualifiedNameExpression
                name: a @28
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@getter::a
                  type: int?
                staticType: int?
              operator: ?. @29
              name: toString @31
              argumentList: ArgumentList
                leftParenthesis: ( @39
                rightParenthesis: ) @40
              resolution: ExecutableInvocationResolution
                element: dart:core::@class::int::@method::toString
                invokeType: String Function()
                type: String
              staticType: String?
          constantInitializer: expression_2
            MethodInvocation
              target: SimpleIdentifier
                token: a @28
                element: <testLibrary>::@getter::a
                staticType: int?
              operator: ?. @29
              methodName: SimpleIdentifier
                token: toString @31
                element: dart:core::@class::int::@method::toString
                staticType: String Function()
              argumentList: ArgumentList
                leftParenthesis: ( @39
                rightParenthesis: ) @40
              staticInvokeType: String Function()
              staticType: String?
          inducedGetter: #F4
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:11)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:24)
          element: <testLibrary>::@getter::b
          inducingVariable: #F3
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: int?
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F3
      type: String?
      constantInitializer2: expression_1
      constantInitializer: expression_2
      getter: <testLibrary>::@getter::b
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: int?
      variable: <testLibrary>::@topLevelVariable::a
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F4
      returnType: String?
      variable: <testLibrary>::@topLevelVariable::b
''');
  }

  test_const_topLevel_methodInvocation_questionPeriodPeriod() async {
    var library = await buildLibrary(r'''
const int? a = 0;
const b = a?..toString();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:11) (firstTokenOffset:11) (offset:11)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            IntegerLiteral
              literal: 0 @15
              staticType: int
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:24) (firstTokenOffset:24) (offset:24)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_1
            CascadeExpression
              target2: UnqualifiedNameExpression
                name: a @28
                resolution: GetterInvocationResolution
                  element: <testLibrary>::@getter::a
                  type: int?
                staticType: int?
              target(v1): SimpleIdentifier
                token: a @28
                element: <testLibrary>::@getter::a
                staticType: int?
              sections
                CascadeSection
                  operator: ?.. @29
                  body: CascadeMethodInvocation
                    name: toString @32
                    argumentList: ArgumentList
                      leftParenthesis: ( @40
                      rightParenthesis: ) @41
                    resolution: ExecutableInvocationResolution
                      element: dart:core::@class::int::@method::toString
                      invokeType: String Function()
                      type: String
                    staticType: String
              cascadeSections
                MethodInvocation
                  operator: ?.. @29
                  methodName: SimpleIdentifier
                    token: toString @32
                    element: dart:core::@class::int::@method::toString
                    staticType: String Function()
                  argumentList: ArgumentList
                    leftParenthesis: ( @40
                    rightParenthesis: ) @41
                  staticInvokeType: String Function()
                  staticType: String
              staticType: int?
          inducedGetter: #F4
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:11)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:24)
          element: <testLibrary>::@getter::b
          inducingVariable: #F3
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: int?
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F3
      type: int?
      constantInitializer2: expression_1
      getter: <testLibrary>::@getter::b
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: int?
      variable: <testLibrary>::@topLevelVariable::a
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F4
      returnType: int?
      variable: <testLibrary>::@topLevelVariable::b
''');
  }

  test_const_topLevel_nullAware_propertyAccess() async {
    var library = await buildLibrary(r'''
const String? a = '';

const List<int?> b = [a?.length];
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:14) (firstTokenOffset:14) (offset:14)
          element: <testLibrary>::@topLevelVariable::a
          constantInitializer2: expression_0
            SimpleStringLiteral
              literal: '' @18
          inducedGetter: #F2
        #F3 hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:40) (firstTokenOffset:40) (offset:40)
          element: <testLibrary>::@topLevelVariable::b
          constantInitializer2: expression_1
            ListLiteral
              leftBracket: [ @44
              elements2
                ReceiverPropertyExtraction
                  receiver: UnqualifiedNameExpression
                    name: a @45
                    resolution: GetterInvocationResolution
                      element: <testLibrary>::@getter::a
                      type: String?
                    staticType: String?
                  operator: ?. @46
                  name: length @48
                  resolution: GetterInvocationResolution
                    element: dart:core::@class::String::@getter::length
                    type: int
                  staticType: int?
              elements(v1)
                PropertyAccess
                  target: SimpleIdentifier
                    token: a @45
                    element: <testLibrary>::@getter::a
                    staticType: String?
                  operator: ?. @46
                  propertyName: SimpleIdentifier
                    token: length @48
                    element: dart:core::@class::String::@getter::length
                    staticType: int
                  staticType: int?
              rightBracket: ] @54
              staticType: List<int?>
          inducedGetter: #F4
      getters
        #F2 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:14)
          element: <testLibrary>::@getter::a
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:40)
          element: <testLibrary>::@getter::b
          inducingVariable: #F3
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic a
      reference: <testLibrary>::@topLevelVariable::a
      firstFragment: #F1
      type: String?
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::a
    hasInitializer isConst isOriginDeclaration isStatic b
      reference: <testLibrary>::@topLevelVariable::b
      firstFragment: #F3
      type: List<int?>
      constantInitializer2: expression_1
      getter: <testLibrary>::@getter::b
  getters
    isOriginVariable isStatic a
      reference: <testLibrary>::@getter::a
      firstFragment: #F2
      returnType: String?
      variable: <testLibrary>::@topLevelVariable::a
    isOriginVariable isStatic b
      reference: <testLibrary>::@getter::b
      firstFragment: #F4
      returnType: List<int?>
      variable: <testLibrary>::@topLevelVariable::b
''');
  }

  test_const_topLevel_parenthesis() async {
    var library = await buildLibrary(r'''
const int v1 = (1 + 2) * 3;
const int v2 = -(1 + 2);
const int v3 = ('aaa' + 'bbb').length;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasInitializer isConst isOriginDeclaration isStatic v1 (nameOffset:10) (firstTokenOffset:10) (offset:10)
          element: <testLibrary>::@topLevelVariable::v1
          constantInitializer2: expression_0
            BinaryOperatorInvocation
              leftOperand: ParenthesizedExpression
                leftParenthesis: ( @15
                expression2: BinaryOperatorInvocation
                  leftOperand: IntegerLiteral
                    literal: 1 @16
                    staticType: int
                  operator: + @18
                  rightOperand: IntegerLiteral
                    literal: 2 @20
                    staticType: int
                  binaryOperator: add
                  element: dart:core::@class::num::@method::+
                  staticType: int
                rightParenthesis: ) @21
                staticType: int
              operator: * @23
              rightOperand: IntegerLiteral
                literal: 3 @25
                staticType: int
              binaryOperator: multiply
              element: dart:core::@class::num::@method::*
              staticType: int
          constantInitializer: expression_1
            BinaryExpression
              leftOperand: ParenthesizedExpression
                leftParenthesis: ( @15
                expression: BinaryExpression
                  leftOperand: IntegerLiteral
                    literal: 1 @16
                    staticType: int
                  operator: + @18
                  rightOperand: IntegerLiteral
                    literal: 2 @20
                    staticType: int
                  element: dart:core::@class::num::@method::+
                  staticInvokeType: num Function(num)
                  staticType: int
                rightParenthesis: ) @21
                staticType: int
              operator: * @23
              rightOperand: IntegerLiteral
                literal: 3 @25
                staticType: int
              element: dart:core::@class::num::@method::*
              staticInvokeType: num Function(num)
              staticType: int
          inducedGetter: #F2
        #F3 hasInitializer isConst isOriginDeclaration isStatic v2 (nameOffset:38) (firstTokenOffset:38) (offset:38)
          element: <testLibrary>::@topLevelVariable::v2
          constantInitializer2: expression_2
            UnaryOperatorInvocation
              operator: - @43
              operand: ParenthesizedExpression
                leftParenthesis: ( @44
                expression2: BinaryOperatorInvocation
                  leftOperand: IntegerLiteral
                    literal: 1 @45
                    staticType: int
                  operator: + @47
                  rightOperand: IntegerLiteral
                    literal: 2 @49
                    staticType: int
                  binaryOperator: add
                  element: dart:core::@class::num::@method::+
                  staticType: int
                rightParenthesis: ) @50
                staticType: int
              unaryOperator: negate
              element: dart:core::@class::int::@method::unary-
              staticType: int
          constantInitializer: expression_3
            PrefixExpression
              operator: - @43
              operand: ParenthesizedExpression
                leftParenthesis: ( @44
                expression: BinaryExpression
                  leftOperand: IntegerLiteral
                    literal: 1 @45
                    staticType: int
                  operator: + @47
                  rightOperand: IntegerLiteral
                    literal: 2 @49
                    staticType: int
                  element: dart:core::@class::num::@method::+
                  staticInvokeType: num Function(num)
                  staticType: int
                rightParenthesis: ) @50
                staticType: int
              element: dart:core::@class::int::@method::unary-
              staticType: int
          inducedGetter: #F4
        #F5 hasInitializer isConst isOriginDeclaration isStatic v3 (nameOffset:63) (firstTokenOffset:63) (offset:63)
          element: <testLibrary>::@topLevelVariable::v3
          constantInitializer2: expression_4
            ReceiverPropertyExtraction
              receiver: ParenthesizedExpression
                leftParenthesis: ( @68
                expression2: BinaryOperatorInvocation
                  leftOperand: SimpleStringLiteral
                    literal: 'aaa' @69
                  operator: + @75
                  rightOperand: SimpleStringLiteral
                    literal: 'bbb' @77
                  binaryOperator: add
                  element: dart:core::@class::String::@method::+
                  staticType: String
                rightParenthesis: ) @82
                staticType: String
              operator: . @83
              name: length @84
              resolution: GetterInvocationResolution
                element: dart:core::@class::String::@getter::length
                type: int
              staticType: int
          constantInitializer: expression_5
            PropertyAccess
              target: ParenthesizedExpression
                leftParenthesis: ( @68
                expression: BinaryExpression
                  leftOperand: SimpleStringLiteral
                    literal: 'aaa' @69
                  operator: + @75
                  rightOperand: SimpleStringLiteral
                    literal: 'bbb' @77
                  element: dart:core::@class::String::@method::+
                  staticInvokeType: String Function(String)
                  staticType: String
                rightParenthesis: ) @82
                staticType: String
              operator: . @83
              propertyName: SimpleIdentifier
                token: length @84
                element: dart:core::@class::String::@getter::length
                staticType: int
              staticType: int
          inducedGetter: #F6
      getters
        #F2 isComplete isOriginVariable isStatic v1 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:10)
          element: <testLibrary>::@getter::v1
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic v2 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:38)
          element: <testLibrary>::@getter::v2
          inducingVariable: #F3
        #F6 isComplete isOriginVariable isStatic v3 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:63)
          element: <testLibrary>::@getter::v3
          inducingVariable: #F5
  topLevelVariables
    hasInitializer isConst isOriginDeclaration isStatic v1
      reference: <testLibrary>::@topLevelVariable::v1
      firstFragment: #F1
      type: int
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::v1
    hasInitializer isConst isOriginDeclaration isStatic v2
      reference: <testLibrary>::@topLevelVariable::v2
      firstFragment: #F3
      type: int
      constantInitializer2: expression_2
      constantInitializer: expression_3
      getter: <testLibrary>::@getter::v2
    hasInitializer isConst isOriginDeclaration isStatic v3
      reference: <testLibrary>::@topLevelVariable::v3
      firstFragment: #F5
      type: int
      constantInitializer2: expression_4
      constantInitializer: expression_5
      getter: <testLibrary>::@getter::v3
  getters
    isOriginVariable isStatic v1
      reference: <testLibrary>::@getter::v1
      firstFragment: #F2
      returnType: int
      variable: <testLibrary>::@topLevelVariable::v1
    isOriginVariable isStatic v2
      reference: <testLibrary>::@getter::v2
      firstFragment: #F4
      returnType: int
      variable: <testLibrary>::@topLevelVariable::v2
    isOriginVariable isStatic v3
      reference: <testLibrary>::@getter::v3
      firstFragment: #F6
      returnType: int
      variable: <testLibrary>::@topLevelVariable::v3
''');
  }

  test_const_topLevel_prefix() async {
    var library = await buildLibrary(r'''
const vNotEqual = 1 != 2;
const vNot = !true;
const vNegate = -1;
const vComplement = ~1;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vNotEqual (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::vNotEqual
          constantInitializer2: expression_0
            BinaryOperatorInvocation
              leftOperand: IntegerLiteral
                literal: 1 @18
                staticType: int
              operator: != @20
              rightOperand: IntegerLiteral
                literal: 2 @23
                staticType: int
              binaryOperator: notEqual
              element: dart:core::@class::num::@method::==
              staticType: bool
          constantInitializer: expression_1
            BinaryExpression
              leftOperand: IntegerLiteral
                literal: 1 @18
                staticType: int
              operator: != @20
              rightOperand: IntegerLiteral
                literal: 2 @23
                staticType: int
              element: dart:core::@class::num::@method::==
              staticInvokeType: bool Function(Object)
              staticType: bool
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vNot (nameOffset:32) (firstTokenOffset:32) (offset:32)
          element: <testLibrary>::@topLevelVariable::vNot
          constantInitializer2: expression_2
            LogicalNot
              operator: ! @39
              operand: BooleanLiteral
                literal: true @40
                staticType: bool
              staticType: bool
          constantInitializer: expression_3
            PrefixExpression
              operator: ! @39
              operand: BooleanLiteral
                literal: true @40
                staticType: bool
              element: <null>
              staticType: bool
          inducedGetter: #F4
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vNegate (nameOffset:52) (firstTokenOffset:52) (offset:52)
          element: <testLibrary>::@topLevelVariable::vNegate
          constantInitializer2: expression_4
            UnaryOperatorInvocation
              operator: - @62
              operand: IntegerLiteral
                literal: 1 @63
                staticType: int
              unaryOperator: negate
              element: dart:core::@class::int::@method::unary-
              staticType: int
          constantInitializer: expression_5
            PrefixExpression
              operator: - @62
              operand: IntegerLiteral
                literal: 1 @63
                staticType: int
              element: dart:core::@class::int::@method::unary-
              staticType: int
          inducedGetter: #F6
        #F7 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vComplement (nameOffset:72) (firstTokenOffset:72) (offset:72)
          element: <testLibrary>::@topLevelVariable::vComplement
          constantInitializer2: expression_6
            UnaryOperatorInvocation
              operator: ~ @86
              operand: IntegerLiteral
                literal: 1 @87
                staticType: int
              unaryOperator: bitwiseComplement
              element: dart:core::@class::int::@method::~
              staticType: int
          constantInitializer: expression_7
            PrefixExpression
              operator: ~ @86
              operand: IntegerLiteral
                literal: 1 @87
                staticType: int
              element: dart:core::@class::int::@method::~
              staticType: int
          inducedGetter: #F8
      getters
        #F2 isComplete isOriginVariable isStatic vNotEqual (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::vNotEqual
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic vNot (nameOffset:<null>) (firstTokenOffset:<null>) (offset:32)
          element: <testLibrary>::@getter::vNot
          inducingVariable: #F3
        #F6 isComplete isOriginVariable isStatic vNegate (nameOffset:<null>) (firstTokenOffset:<null>) (offset:52)
          element: <testLibrary>::@getter::vNegate
          inducingVariable: #F5
        #F8 isComplete isOriginVariable isStatic vComplement (nameOffset:<null>) (firstTokenOffset:<null>) (offset:72)
          element: <testLibrary>::@getter::vComplement
          inducingVariable: #F7
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vNotEqual
      reference: <testLibrary>::@topLevelVariable::vNotEqual
      firstFragment: #F1
      type: bool
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::vNotEqual
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vNot
      reference: <testLibrary>::@topLevelVariable::vNot
      firstFragment: #F3
      type: bool
      constantInitializer2: expression_2
      constantInitializer: expression_3
      getter: <testLibrary>::@getter::vNot
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vNegate
      reference: <testLibrary>::@topLevelVariable::vNegate
      firstFragment: #F5
      type: int
      constantInitializer2: expression_4
      constantInitializer: expression_5
      getter: <testLibrary>::@getter::vNegate
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vComplement
      reference: <testLibrary>::@topLevelVariable::vComplement
      firstFragment: #F7
      type: int
      constantInitializer2: expression_6
      constantInitializer: expression_7
      getter: <testLibrary>::@getter::vComplement
  getters
    isOriginVariable isStatic vNotEqual
      reference: <testLibrary>::@getter::vNotEqual
      firstFragment: #F2
      returnType: bool
      variable: <testLibrary>::@topLevelVariable::vNotEqual
    isOriginVariable isStatic vNot
      reference: <testLibrary>::@getter::vNot
      firstFragment: #F4
      returnType: bool
      variable: <testLibrary>::@topLevelVariable::vNot
    isOriginVariable isStatic vNegate
      reference: <testLibrary>::@getter::vNegate
      firstFragment: #F6
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vNegate
    isOriginVariable isStatic vComplement
      reference: <testLibrary>::@getter::vComplement
      firstFragment: #F8
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vComplement
''');
  }

  test_const_topLevel_super() async {
    var library = await buildLibrary(r'''
const vSuper = super;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vSuper (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::vSuper
          constantInitializer2: expression_0
            InvalidSuperExpression
              superReference: SuperReference
                superKeyword: super @15
              staticType: InvalidType
          constantInitializer: expression_1
            SuperExpression
              superKeyword: super @15
              staticType: InvalidType
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic vSuper (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::vSuper
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vSuper
      reference: <testLibrary>::@topLevelVariable::vSuper
      firstFragment: #F1
      type: InvalidType
      constantInitializer2: expression_0
      constantInitializer: expression_1
      getter: <testLibrary>::@getter::vSuper
  getters
    isOriginVariable isStatic vSuper
      reference: <testLibrary>::@getter::vSuper
      firstFragment: #F2
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::vSuper
''');
  }

  test_const_topLevel_this() async {
    var library = await buildLibrary(r'''
const vThis = this;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vThis (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::vThis
          constantInitializer2: expression_0
            ThisExpression
              thisKeyword: this @14
              staticType: InvalidType
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic vThis (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::vThis
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vThis
      reference: <testLibrary>::@topLevelVariable::vThis
      firstFragment: #F1
      type: InvalidType
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::vThis
  getters
    isOriginVariable isStatic vThis
      reference: <testLibrary>::@getter::vThis
      firstFragment: #F2
      returnType: InvalidType
      variable: <testLibrary>::@topLevelVariable::vThis
''');
  }

  test_const_topLevel_throw() async {
    var library = await buildLibrary(r'''
const c = throw 42;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic c (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::c
          constantInitializer2: expression_0
            ThrowExpression
              throwKeyword: throw @10
              expression2: IntegerLiteral
                literal: 42 @16
                staticType: int
              staticType: Never
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic c (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::c
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer c
      reference: <testLibrary>::@topLevelVariable::c
      firstFragment: #F1
      type: Never
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::c
  getters
    isOriginVariable isStatic c
      reference: <testLibrary>::@getter::c
      firstFragment: #F2
      returnType: Never
      variable: <testLibrary>::@topLevelVariable::c
''');
  }

  test_const_topLevel_typedList() async {
    var library = await buildLibrary(r'''
const vNull = const <Null>[];
const vDynamic = const <dynamic>[1, 2, 3];
const vInterfaceNoTypeParameters = const <int>[1, 2, 3];
const vInterfaceNoTypeArguments = const <List>[];
const vInterfaceWithTypeArguments = const <List<String>>[];
const vInterfaceWithTypeArguments2 = const <Map<int, List<String>>>[];
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vNull (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::vNull
          constantInitializer2: expression_0
            ListLiteral
              constKeyword: const @14
              typeArguments: TypeArgumentList
                leftBracket: < @20
                arguments
                  NamedType
                    name: Null @21
                    element: dart:core::@class::Null
                    type: Null
                rightBracket: > @25
              leftBracket: [ @26
              rightBracket: ] @27
              staticType: List<Null>
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vDynamic (nameOffset:36) (firstTokenOffset:36) (offset:36)
          element: <testLibrary>::@topLevelVariable::vDynamic
          constantInitializer2: expression_1
            ListLiteral
              constKeyword: const @47
              typeArguments: TypeArgumentList
                leftBracket: < @53
                arguments
                  NamedType
                    name: dynamic @54
                    element: dynamic
                    type: dynamic
                rightBracket: > @61
              leftBracket: [ @62
              elements2
                IntegerLiteral
                  literal: 1 @63
                  staticType: int
                IntegerLiteral
                  literal: 2 @66
                  staticType: int
                IntegerLiteral
                  literal: 3 @69
                  staticType: int
              rightBracket: ] @70
              staticType: List<dynamic>
          inducedGetter: #F4
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vInterfaceNoTypeParameters (nameOffset:79) (firstTokenOffset:79) (offset:79)
          element: <testLibrary>::@topLevelVariable::vInterfaceNoTypeParameters
          constantInitializer2: expression_2
            ListLiteral
              constKeyword: const @108
              typeArguments: TypeArgumentList
                leftBracket: < @114
                arguments
                  NamedType
                    name: int @115
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @118
              leftBracket: [ @119
              elements2
                IntegerLiteral
                  literal: 1 @120
                  staticType: int
                IntegerLiteral
                  literal: 2 @123
                  staticType: int
                IntegerLiteral
                  literal: 3 @126
                  staticType: int
              rightBracket: ] @127
              staticType: List<int>
          inducedGetter: #F6
        #F7 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vInterfaceNoTypeArguments (nameOffset:136) (firstTokenOffset:136) (offset:136)
          element: <testLibrary>::@topLevelVariable::vInterfaceNoTypeArguments
          constantInitializer2: expression_3
            ListLiteral
              constKeyword: const @164
              typeArguments: TypeArgumentList
                leftBracket: < @170
                arguments
                  NamedType
                    name: List @171
                    element: dart:core::@class::List
                    type: List<dynamic>
                rightBracket: > @175
              leftBracket: [ @176
              rightBracket: ] @177
              staticType: List<List<dynamic>>
          inducedGetter: #F8
        #F9 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vInterfaceWithTypeArguments (nameOffset:186) (firstTokenOffset:186) (offset:186)
          element: <testLibrary>::@topLevelVariable::vInterfaceWithTypeArguments
          constantInitializer2: expression_4
            ListLiteral
              constKeyword: const @216
              typeArguments: TypeArgumentList
                leftBracket: < @222
                arguments
                  NamedType
                    name: List @223
                    typeArguments: TypeArgumentList
                      leftBracket: < @227
                      arguments
                        NamedType
                          name: String @228
                          element: dart:core::@class::String
                          type: String
                      rightBracket: > @234
                    element: dart:core::@class::List
                    type: List<String>
                rightBracket: > @235
              leftBracket: [ @236
              rightBracket: ] @237
              staticType: List<List<String>>
          inducedGetter: #F10
        #F11 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vInterfaceWithTypeArguments2 (nameOffset:246) (firstTokenOffset:246) (offset:246)
          element: <testLibrary>::@topLevelVariable::vInterfaceWithTypeArguments2
          constantInitializer2: expression_5
            ListLiteral
              constKeyword: const @277
              typeArguments: TypeArgumentList
                leftBracket: < @283
                arguments
                  NamedType
                    name: Map @284
                    typeArguments: TypeArgumentList
                      leftBracket: < @287
                      arguments
                        NamedType
                          name: int @288
                          element: dart:core::@class::int
                          type: int
                        NamedType
                          name: List @293
                          typeArguments: TypeArgumentList
                            leftBracket: < @297
                            arguments
                              NamedType
                                name: String @298
                                element: dart:core::@class::String
                                type: String
                            rightBracket: > @304
                          element: dart:core::@class::List
                          type: List<String>
                      rightBracket: > @305
                    element: dart:core::@class::Map
                    type: Map<int, List<String>>
                rightBracket: > @306
              leftBracket: [ @307
              rightBracket: ] @308
              staticType: List<Map<int, List<String>>>
          inducedGetter: #F12
      getters
        #F2 isComplete isOriginVariable isStatic vNull (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::vNull
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic vDynamic (nameOffset:<null>) (firstTokenOffset:<null>) (offset:36)
          element: <testLibrary>::@getter::vDynamic
          inducingVariable: #F3
        #F6 isComplete isOriginVariable isStatic vInterfaceNoTypeParameters (nameOffset:<null>) (firstTokenOffset:<null>) (offset:79)
          element: <testLibrary>::@getter::vInterfaceNoTypeParameters
          inducingVariable: #F5
        #F8 isComplete isOriginVariable isStatic vInterfaceNoTypeArguments (nameOffset:<null>) (firstTokenOffset:<null>) (offset:136)
          element: <testLibrary>::@getter::vInterfaceNoTypeArguments
          inducingVariable: #F7
        #F10 isComplete isOriginVariable isStatic vInterfaceWithTypeArguments (nameOffset:<null>) (firstTokenOffset:<null>) (offset:186)
          element: <testLibrary>::@getter::vInterfaceWithTypeArguments
          inducingVariable: #F9
        #F12 isComplete isOriginVariable isStatic vInterfaceWithTypeArguments2 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:246)
          element: <testLibrary>::@getter::vInterfaceWithTypeArguments2
          inducingVariable: #F11
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vNull
      reference: <testLibrary>::@topLevelVariable::vNull
      firstFragment: #F1
      type: List<Null>
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::vNull
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vDynamic
      reference: <testLibrary>::@topLevelVariable::vDynamic
      firstFragment: #F3
      type: List<dynamic>
      constantInitializer2: expression_1
      getter: <testLibrary>::@getter::vDynamic
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vInterfaceNoTypeParameters
      reference: <testLibrary>::@topLevelVariable::vInterfaceNoTypeParameters
      firstFragment: #F5
      type: List<int>
      constantInitializer2: expression_2
      getter: <testLibrary>::@getter::vInterfaceNoTypeParameters
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vInterfaceNoTypeArguments
      reference: <testLibrary>::@topLevelVariable::vInterfaceNoTypeArguments
      firstFragment: #F7
      type: List<List<dynamic>>
      constantInitializer2: expression_3
      getter: <testLibrary>::@getter::vInterfaceNoTypeArguments
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vInterfaceWithTypeArguments
      reference: <testLibrary>::@topLevelVariable::vInterfaceWithTypeArguments
      firstFragment: #F9
      type: List<List<String>>
      constantInitializer2: expression_4
      getter: <testLibrary>::@getter::vInterfaceWithTypeArguments
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vInterfaceWithTypeArguments2
      reference: <testLibrary>::@topLevelVariable::vInterfaceWithTypeArguments2
      firstFragment: #F11
      type: List<Map<int, List<String>>>
      constantInitializer2: expression_5
      getter: <testLibrary>::@getter::vInterfaceWithTypeArguments2
  getters
    isOriginVariable isStatic vNull
      reference: <testLibrary>::@getter::vNull
      firstFragment: #F2
      returnType: List<Null>
      variable: <testLibrary>::@topLevelVariable::vNull
    isOriginVariable isStatic vDynamic
      reference: <testLibrary>::@getter::vDynamic
      firstFragment: #F4
      returnType: List<dynamic>
      variable: <testLibrary>::@topLevelVariable::vDynamic
    isOriginVariable isStatic vInterfaceNoTypeParameters
      reference: <testLibrary>::@getter::vInterfaceNoTypeParameters
      firstFragment: #F6
      returnType: List<int>
      variable: <testLibrary>::@topLevelVariable::vInterfaceNoTypeParameters
    isOriginVariable isStatic vInterfaceNoTypeArguments
      reference: <testLibrary>::@getter::vInterfaceNoTypeArguments
      firstFragment: #F8
      returnType: List<List<dynamic>>
      variable: <testLibrary>::@topLevelVariable::vInterfaceNoTypeArguments
    isOriginVariable isStatic vInterfaceWithTypeArguments
      reference: <testLibrary>::@getter::vInterfaceWithTypeArguments
      firstFragment: #F10
      returnType: List<List<String>>
      variable: <testLibrary>::@topLevelVariable::vInterfaceWithTypeArguments
    isOriginVariable isStatic vInterfaceWithTypeArguments2
      reference: <testLibrary>::@getter::vInterfaceWithTypeArguments2
      firstFragment: #F12
      returnType: List<Map<int, List<String>>>
      variable: <testLibrary>::@topLevelVariable::vInterfaceWithTypeArguments2
''');
  }

  test_const_topLevel_typedList_imported() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {}
''');
    var library = await buildLibrary(r'''
import 'a.dart';

const v = const <C>[];
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:24) (firstTokenOffset:24) (offset:24)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            ListLiteral
              constKeyword: const @28
              typeArguments: TypeArgumentList
                leftBracket: < @34
                arguments
                  NamedType
                    name: C @35
                    element: package:test/a.dart::@class::C
                    type: C
                rightBracket: > @36
              leftBracket: [ @37
              rightBracket: ] @38
              staticType: List<C>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:24)
          element: <testLibrary>::@getter::v
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F1
      type: List<C>
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F2
      returnType: List<C>
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_topLevel_typedList_importedWithPrefix() async {
    newFile('$testPackageLibPath/a.dart', r'''
class C {}
''');
    var library = await buildLibrary(r'''
import 'a.dart' as p;

const v = const <p.C>[];
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      libraryImports
        package:test/a.dart as p (nameOffset:19) (firstTokenOffset:<null>) (offset:19)
      prefixes
        <testLibraryFragment>::@prefix::p
          fragments: @19
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:29) (firstTokenOffset:29) (offset:29)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            ListLiteral
              constKeyword: const @33
              typeArguments: TypeArgumentList
                leftBracket: < @39
                arguments
                  NamedType
                    importPrefix: ImportPrefixReference
                      name: p @40
                      period: . @41
                      element: <testLibraryFragment>::@prefix::p
                    name: C @42
                    element: package:test/a.dart::@class::C
                    type: C
                rightBracket: > @43
              leftBracket: [ @44
              rightBracket: ] @45
              staticType: List<C>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:29)
          element: <testLibrary>::@getter::v
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F1
      type: List<C>
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F2
      returnType: List<C>
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_topLevel_typedList_typedefArgument() async {
    var library = await buildLibrary(r'''
// %before-language-feature: remove-old-function-syntax
typedef int F(String id);
const v = const <F>[];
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
      topLevelVariables
        #F2 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:48) (firstTokenOffset:48) (offset:48)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            ListLiteral
              constKeyword: const @52
              typeArguments: TypeArgumentList
                leftBracket: < @58
                arguments
                  NamedType
                    name: F @59
                    element: <testLibrary>::@typeAlias::F
                    type: int Function(String)
                      alias: <testLibrary>::@typeAlias::F
                rightBracket: > @60
              leftBracket: [ @61
              rightBracket: ] @62
              staticType: List<int Function(String)>
          inducedGetter: #F3
      getters
        #F3 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:48)
          element: <testLibrary>::@getter::v
          inducingVariable: #F2
  typeAliases
    isSimplyBounded F
      reference: <testLibrary>::@typeAlias::F
      firstFragment: #F1
      aliasedType: int Function(String)
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F2
      type: List<int Function(String)>
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F3
      returnType: List<int Function(String)>
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_topLevel_typedMap() async {
    var library = await buildLibrary(r'''
const vDynamic1 = const <dynamic, int>{};
const vDynamic2 = const <int, dynamic>{};
const vInterface = const <int, String>{};
const vInterfaceWithTypeArguments = const <int, List<String>>{};
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vDynamic1 (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::vDynamic1
          constantInitializer2: expression_0
            SetOrMapLiteral
              constKeyword: const @18
              typeArguments: TypeArgumentList
                leftBracket: < @24
                arguments
                  NamedType
                    name: dynamic @25
                    element: dynamic
                    type: dynamic
                  NamedType
                    name: int @34
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @37
              leftBracket: { @38
              rightBracket: } @39
              isMap: true
              staticType: Map<dynamic, int>
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vDynamic2 (nameOffset:48) (firstTokenOffset:48) (offset:48)
          element: <testLibrary>::@topLevelVariable::vDynamic2
          constantInitializer2: expression_1
            SetOrMapLiteral
              constKeyword: const @60
              typeArguments: TypeArgumentList
                leftBracket: < @66
                arguments
                  NamedType
                    name: int @67
                    element: dart:core::@class::int
                    type: int
                  NamedType
                    name: dynamic @72
                    element: dynamic
                    type: dynamic
                rightBracket: > @79
              leftBracket: { @80
              rightBracket: } @81
              isMap: true
              staticType: Map<int, dynamic>
          inducedGetter: #F4
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vInterface (nameOffset:90) (firstTokenOffset:90) (offset:90)
          element: <testLibrary>::@topLevelVariable::vInterface
          constantInitializer2: expression_2
            SetOrMapLiteral
              constKeyword: const @103
              typeArguments: TypeArgumentList
                leftBracket: < @109
                arguments
                  NamedType
                    name: int @110
                    element: dart:core::@class::int
                    type: int
                  NamedType
                    name: String @115
                    element: dart:core::@class::String
                    type: String
                rightBracket: > @121
              leftBracket: { @122
              rightBracket: } @123
              isMap: true
              staticType: Map<int, String>
          inducedGetter: #F6
        #F7 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vInterfaceWithTypeArguments (nameOffset:132) (firstTokenOffset:132) (offset:132)
          element: <testLibrary>::@topLevelVariable::vInterfaceWithTypeArguments
          constantInitializer2: expression_3
            SetOrMapLiteral
              constKeyword: const @162
              typeArguments: TypeArgumentList
                leftBracket: < @168
                arguments
                  NamedType
                    name: int @169
                    element: dart:core::@class::int
                    type: int
                  NamedType
                    name: List @174
                    typeArguments: TypeArgumentList
                      leftBracket: < @178
                      arguments
                        NamedType
                          name: String @179
                          element: dart:core::@class::String
                          type: String
                      rightBracket: > @185
                    element: dart:core::@class::List
                    type: List<String>
                rightBracket: > @186
              leftBracket: { @187
              rightBracket: } @188
              isMap: true
              staticType: Map<int, List<String>>
          inducedGetter: #F8
      getters
        #F2 isComplete isOriginVariable isStatic vDynamic1 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::vDynamic1
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic vDynamic2 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:48)
          element: <testLibrary>::@getter::vDynamic2
          inducingVariable: #F3
        #F6 isComplete isOriginVariable isStatic vInterface (nameOffset:<null>) (firstTokenOffset:<null>) (offset:90)
          element: <testLibrary>::@getter::vInterface
          inducingVariable: #F5
        #F8 isComplete isOriginVariable isStatic vInterfaceWithTypeArguments (nameOffset:<null>) (firstTokenOffset:<null>) (offset:132)
          element: <testLibrary>::@getter::vInterfaceWithTypeArguments
          inducingVariable: #F7
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vDynamic1
      reference: <testLibrary>::@topLevelVariable::vDynamic1
      firstFragment: #F1
      type: Map<dynamic, int>
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::vDynamic1
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vDynamic2
      reference: <testLibrary>::@topLevelVariable::vDynamic2
      firstFragment: #F3
      type: Map<int, dynamic>
      constantInitializer2: expression_1
      getter: <testLibrary>::@getter::vDynamic2
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vInterface
      reference: <testLibrary>::@topLevelVariable::vInterface
      firstFragment: #F5
      type: Map<int, String>
      constantInitializer2: expression_2
      getter: <testLibrary>::@getter::vInterface
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vInterfaceWithTypeArguments
      reference: <testLibrary>::@topLevelVariable::vInterfaceWithTypeArguments
      firstFragment: #F7
      type: Map<int, List<String>>
      constantInitializer2: expression_3
      getter: <testLibrary>::@getter::vInterfaceWithTypeArguments
  getters
    isOriginVariable isStatic vDynamic1
      reference: <testLibrary>::@getter::vDynamic1
      firstFragment: #F2
      returnType: Map<dynamic, int>
      variable: <testLibrary>::@topLevelVariable::vDynamic1
    isOriginVariable isStatic vDynamic2
      reference: <testLibrary>::@getter::vDynamic2
      firstFragment: #F4
      returnType: Map<int, dynamic>
      variable: <testLibrary>::@topLevelVariable::vDynamic2
    isOriginVariable isStatic vInterface
      reference: <testLibrary>::@getter::vInterface
      firstFragment: #F6
      returnType: Map<int, String>
      variable: <testLibrary>::@topLevelVariable::vInterface
    isOriginVariable isStatic vInterfaceWithTypeArguments
      reference: <testLibrary>::@getter::vInterfaceWithTypeArguments
      firstFragment: #F8
      returnType: Map<int, List<String>>
      variable: <testLibrary>::@topLevelVariable::vInterfaceWithTypeArguments
''');
  }

  test_const_topLevel_typedSet() async {
    var library = await buildLibrary(r'''
const vDynamic1 = const <dynamic>{};
const vInterface = const <int>{};
const vInterfaceWithTypeArguments = const <List<String>>{};
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vDynamic1 (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::vDynamic1
          constantInitializer2: expression_0
            SetOrMapLiteral
              constKeyword: const @18
              typeArguments: TypeArgumentList
                leftBracket: < @24
                arguments
                  NamedType
                    name: dynamic @25
                    element: dynamic
                    type: dynamic
                rightBracket: > @32
              leftBracket: { @33
              rightBracket: } @34
              isMap: false
              staticType: Set<dynamic>
          inducedGetter: #F2
        #F3 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vInterface (nameOffset:43) (firstTokenOffset:43) (offset:43)
          element: <testLibrary>::@topLevelVariable::vInterface
          constantInitializer2: expression_1
            SetOrMapLiteral
              constKeyword: const @56
              typeArguments: TypeArgumentList
                leftBracket: < @62
                arguments
                  NamedType
                    name: int @63
                    element: dart:core::@class::int
                    type: int
                rightBracket: > @66
              leftBracket: { @67
              rightBracket: } @68
              isMap: false
              staticType: Set<int>
          inducedGetter: #F4
        #F5 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic vInterfaceWithTypeArguments (nameOffset:77) (firstTokenOffset:77) (offset:77)
          element: <testLibrary>::@topLevelVariable::vInterfaceWithTypeArguments
          constantInitializer2: expression_2
            SetOrMapLiteral
              constKeyword: const @107
              typeArguments: TypeArgumentList
                leftBracket: < @113
                arguments
                  NamedType
                    name: List @114
                    typeArguments: TypeArgumentList
                      leftBracket: < @118
                      arguments
                        NamedType
                          name: String @119
                          element: dart:core::@class::String
                          type: String
                      rightBracket: > @125
                    element: dart:core::@class::List
                    type: List<String>
                rightBracket: > @126
              leftBracket: { @127
              rightBracket: } @128
              isMap: false
              staticType: Set<List<String>>
          inducedGetter: #F6
      getters
        #F2 isComplete isOriginVariable isStatic vDynamic1 (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::vDynamic1
          inducingVariable: #F1
        #F4 isComplete isOriginVariable isStatic vInterface (nameOffset:<null>) (firstTokenOffset:<null>) (offset:43)
          element: <testLibrary>::@getter::vInterface
          inducingVariable: #F3
        #F6 isComplete isOriginVariable isStatic vInterfaceWithTypeArguments (nameOffset:<null>) (firstTokenOffset:<null>) (offset:77)
          element: <testLibrary>::@getter::vInterfaceWithTypeArguments
          inducingVariable: #F5
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vDynamic1
      reference: <testLibrary>::@topLevelVariable::vDynamic1
      firstFragment: #F1
      type: Set<dynamic>
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::vDynamic1
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vInterface
      reference: <testLibrary>::@topLevelVariable::vInterface
      firstFragment: #F3
      type: Set<int>
      constantInitializer2: expression_1
      getter: <testLibrary>::@getter::vInterface
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer vInterfaceWithTypeArguments
      reference: <testLibrary>::@topLevelVariable::vInterfaceWithTypeArguments
      firstFragment: #F5
      type: Set<List<String>>
      constantInitializer2: expression_2
      getter: <testLibrary>::@getter::vInterfaceWithTypeArguments
  getters
    isOriginVariable isStatic vDynamic1
      reference: <testLibrary>::@getter::vDynamic1
      firstFragment: #F2
      returnType: Set<dynamic>
      variable: <testLibrary>::@topLevelVariable::vDynamic1
    isOriginVariable isStatic vInterface
      reference: <testLibrary>::@getter::vInterface
      firstFragment: #F4
      returnType: Set<int>
      variable: <testLibrary>::@topLevelVariable::vInterface
    isOriginVariable isStatic vInterfaceWithTypeArguments
      reference: <testLibrary>::@getter::vInterfaceWithTypeArguments
      firstFragment: #F6
      returnType: Set<List<String>>
      variable: <testLibrary>::@topLevelVariable::vInterfaceWithTypeArguments
''');
  }

  test_const_topLevel_untypedList() async {
    var library = await buildLibrary(r'''
const v = const [1, 2, 3];
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            ListLiteral
              constKeyword: const @10
              leftBracket: [ @16
              elements2
                IntegerLiteral
                  literal: 1 @17
                  staticType: int
                IntegerLiteral
                  literal: 2 @20
                  staticType: int
                IntegerLiteral
                  literal: 3 @23
                  staticType: int
              rightBracket: ] @24
              staticType: List<int>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::v
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F1
      type: List<int>
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F2
      returnType: List<int>
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_topLevel_untypedMap() async {
    var library = await buildLibrary(r'''
const v = const {0: 'aaa', 1: 'bbb', 2: 'ccc'};
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            SetOrMapLiteral
              constKeyword: const @10
              leftBracket: { @16
              elements2
                MapLiteralEntry
                  key2: IntegerLiteral
                    literal: 0 @17
                    staticType: int
                  separator: : @18
                  value2: SimpleStringLiteral
                    literal: 'aaa' @20
                MapLiteralEntry
                  key2: IntegerLiteral
                    literal: 1 @27
                    staticType: int
                  separator: : @28
                  value2: SimpleStringLiteral
                    literal: 'bbb' @30
                MapLiteralEntry
                  key2: IntegerLiteral
                    literal: 2 @37
                    staticType: int
                  separator: : @38
                  value2: SimpleStringLiteral
                    literal: 'ccc' @40
              rightBracket: } @45
              isMap: true
              staticType: Map<int, String>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::v
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F1
      type: Map<int, String>
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F2
      returnType: Map<int, String>
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_topLevel_untypedSet() async {
    var library = await buildLibrary(r'''
const v = const {0, 1, 2};
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            SetOrMapLiteral
              constKeyword: const @10
              leftBracket: { @16
              elements2
                IntegerLiteral
                  literal: 0 @17
                  staticType: int
                IntegerLiteral
                  literal: 1 @20
                  staticType: int
                IntegerLiteral
                  literal: 2 @23
                  staticType: int
              rightBracket: } @24
              isMap: false
              staticType: Set<int>
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::v
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F1
      type: Set<int>
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F2
      returnType: Set<int>
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_const_typeLiteral() async {
    var library = await buildLibrary(r'''
const v = List<int>;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      topLevelVariables
        #F1 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic v (nameOffset:6) (firstTokenOffset:6) (offset:6)
          element: <testLibrary>::@topLevelVariable::v
          constantInitializer2: expression_0
            TypeLiteral
              type: NamedType
                name: List @10
                typeArguments: TypeArgumentList
                  leftBracket: < @14
                  arguments
                    NamedType
                      name: int @15
                      element: dart:core::@class::int
                      type: int
                  rightBracket: > @18
                element: dart:core::@class::List
                type: List<int>
              staticType: Type
          inducedGetter: #F2
      getters
        #F2 isComplete isOriginVariable isStatic v (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
          element: <testLibrary>::@getter::v
          inducingVariable: #F1
  topLevelVariables
    hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer v
      reference: <testLibrary>::@topLevelVariable::v
      firstFragment: #F1
      type: Type
      constantInitializer2: expression_0
      getter: <testLibrary>::@getter::v
  getters
    isOriginVariable isStatic v
      reference: <testLibrary>::@getter::v
      firstFragment: #F2
      returnType: Type
      variable: <testLibrary>::@topLevelVariable::v
''');
  }

  test_constExpr_pushReference_enum_field() async {
    var library = await buildLibrary(r'''
enum E { a, b, c }

final vValue = E.a;
final vValues = E.values;
final vIndex = E.a.index;
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      enums
        #F1 enum E (nameOffset:5) (firstTokenOffset:0) (offset:5)
          element: <testLibrary>::@enum::E
          fields
            #F2 hasImplicitType hasInitializer isConst isEnumConstant isOriginDeclaration isStatic a (nameOffset:9) (firstTokenOffset:9) (offset:9)
              element: <testLibrary>::@enum::E::@field::a
              constantInitializer2: expression_0
                TypeQualifiedConstructorInvocation
                  constructorReference: ConstructorReference2
                    qualifier: ConstructorQualifier
                      name: E @-1
                      element: <testLibrary>::@enum::E
                      type: E
                    element: <testLibrary>::@enum::E::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @0
                    rightParenthesis: ) @0
                  staticType: E
              constantInitializer: expression_1
                InstanceCreationExpression
                  constructorName: ConstructorName
                    type: NamedType
                      name: E @-1
                      element: <testLibrary>::@enum::E
                      type: E
                    element: <testLibrary>::@enum::E::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @0
                    rightParenthesis: ) @0
                  staticType: E
              inducedGetter: #F3
            #F4 hasImplicitType hasInitializer isConst isEnumConstant isOriginDeclaration isStatic b (nameOffset:12) (firstTokenOffset:12) (offset:12)
              element: <testLibrary>::@enum::E::@field::b
              constantInitializer2: expression_2
                TypeQualifiedConstructorInvocation
                  constructorReference: ConstructorReference2
                    qualifier: ConstructorQualifier
                      name: E @-1
                      element: <testLibrary>::@enum::E
                      type: E
                    element: <testLibrary>::@enum::E::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @0
                    rightParenthesis: ) @0
                  staticType: E
              constantInitializer: expression_3
                InstanceCreationExpression
                  constructorName: ConstructorName
                    type: NamedType
                      name: E @-1
                      element: <testLibrary>::@enum::E
                      type: E
                    element: <testLibrary>::@enum::E::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @0
                    rightParenthesis: ) @0
                  staticType: E
              inducedGetter: #F5
            #F6 hasImplicitType hasInitializer isConst isEnumConstant isOriginDeclaration isStatic c (nameOffset:15) (firstTokenOffset:15) (offset:15)
              element: <testLibrary>::@enum::E::@field::c
              constantInitializer2: expression_4
                TypeQualifiedConstructorInvocation
                  constructorReference: ConstructorReference2
                    qualifier: ConstructorQualifier
                      name: E @-1
                      element: <testLibrary>::@enum::E
                      type: E
                    element: <testLibrary>::@enum::E::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @0
                    rightParenthesis: ) @0
                  staticType: E
              constantInitializer: expression_5
                InstanceCreationExpression
                  constructorName: ConstructorName
                    type: NamedType
                      name: E @-1
                      element: <testLibrary>::@enum::E
                      type: E
                    element: <testLibrary>::@enum::E::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @0
                    rightParenthesis: ) @0
                  staticType: E
              inducedGetter: #F7
            #F8 isConst isOriginEnumValues isStatic values (nameOffset:<null>) (firstTokenOffset:<null>) (offset:5)
              element: <testLibrary>::@enum::E::@field::values
              constantInitializer2: expression_6
                ListLiteral
                  leftBracket: [ @0
                  elements2
                    UnqualifiedNameExpression
                      name: a @-1
                      resolution: GetterInvocationResolution
                        element: <testLibrary>::@enum::E::@getter::a
                        type: E
                      staticType: E
                    UnqualifiedNameExpression
                      name: b @-1
                      resolution: GetterInvocationResolution
                        element: <testLibrary>::@enum::E::@getter::b
                        type: E
                      staticType: E
                    UnqualifiedNameExpression
                      name: c @-1
                      resolution: GetterInvocationResolution
                        element: <testLibrary>::@enum::E::@getter::c
                        type: E
                      staticType: E
                  elements(v1)
                    SimpleIdentifier
                      token: a @-1
                      element: <testLibrary>::@enum::E::@getter::a
                      staticType: E
                    SimpleIdentifier
                      token: b @-1
                      element: <testLibrary>::@enum::E::@getter::b
                      staticType: E
                    SimpleIdentifier
                      token: c @-1
                      element: <testLibrary>::@enum::E::@getter::c
                      staticType: E
                  rightBracket: ] @0
                  staticType: List<E>
              inducedGetter: #F9
          constructors
            #F10 isConst isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:5)
              element: <testLibrary>::@enum::E::@constructor::new
              typeName: E
          getters
            #F3 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:9)
              element: <testLibrary>::@enum::E::@getter::a
              inducingVariable: #F2
            #F5 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:12)
              element: <testLibrary>::@enum::E::@getter::b
              inducingVariable: #F4
            #F7 isComplete isOriginVariable isStatic c (nameOffset:<null>) (firstTokenOffset:<null>) (offset:15)
              element: <testLibrary>::@enum::E::@getter::c
              inducingVariable: #F6
            #F9 isComplete isOriginVariable isStatic values (nameOffset:<null>) (firstTokenOffset:<null>) (offset:5)
              element: <testLibrary>::@enum::E::@getter::values
              inducingVariable: #F8
      topLevelVariables
        #F11 hasImplicitType hasInitializer isFinal isOriginDeclaration isStatic vValue (nameOffset:26) (firstTokenOffset:26) (offset:26)
          element: <testLibrary>::@topLevelVariable::vValue
          inducedGetter: #F12
        #F13 hasImplicitType hasInitializer isFinal isOriginDeclaration isStatic vValues (nameOffset:46) (firstTokenOffset:46) (offset:46)
          element: <testLibrary>::@topLevelVariable::vValues
          inducedGetter: #F14
        #F15 hasImplicitType hasInitializer isFinal isOriginDeclaration isStatic vIndex (nameOffset:72) (firstTokenOffset:72) (offset:72)
          element: <testLibrary>::@topLevelVariable::vIndex
          inducedGetter: #F16
      getters
        #F12 isComplete isOriginVariable isStatic vValue (nameOffset:<null>) (firstTokenOffset:<null>) (offset:26)
          element: <testLibrary>::@getter::vValue
          inducingVariable: #F11
        #F14 isComplete isOriginVariable isStatic vValues (nameOffset:<null>) (firstTokenOffset:<null>) (offset:46)
          element: <testLibrary>::@getter::vValues
          inducingVariable: #F13
        #F16 isComplete isOriginVariable isStatic vIndex (nameOffset:<null>) (firstTokenOffset:<null>) (offset:72)
          element: <testLibrary>::@getter::vIndex
          inducingVariable: #F15
  enums
    isSimplyBounded enum E
      reference: <testLibrary>::@enum::E
      firstFragment: #F1
      supertype: Enum
      fields
        hasImplicitType hasInitializer isConst isEnumConstant isOriginDeclaration isStatic isTypeInferredFromInitializer a
          reference: <testLibrary>::@enum::E::@field::a
          firstFragment: #F2
          type: E
          constantInitializer2: expression_0
          constantInitializer: expression_1
          getter: <testLibrary>::@enum::E::@getter::a
        hasImplicitType hasInitializer isConst isEnumConstant isOriginDeclaration isStatic isTypeInferredFromInitializer b
          reference: <testLibrary>::@enum::E::@field::b
          firstFragment: #F4
          type: E
          constantInitializer2: expression_2
          constantInitializer: expression_3
          getter: <testLibrary>::@enum::E::@getter::b
        hasImplicitType hasInitializer isConst isEnumConstant isOriginDeclaration isStatic isTypeInferredFromInitializer c
          reference: <testLibrary>::@enum::E::@field::c
          firstFragment: #F6
          type: E
          constantInitializer2: expression_4
          constantInitializer: expression_5
          getter: <testLibrary>::@enum::E::@getter::c
        isConst isOriginEnumValues isStatic values
          reference: <testLibrary>::@enum::E::@field::values
          firstFragment: #F8
          type: List<E>
          constantInitializer2: expression_6
          getter: <testLibrary>::@enum::E::@getter::values
      constructors
        isConst isOriginImplicitDefault new
          reference: <testLibrary>::@enum::E::@constructor::new
          firstFragment: #F10
          superConstructor: dart:core::@class::Enum::@constructor::new
      getters
        isOriginVariable isStatic a
          reference: <testLibrary>::@enum::E::@getter::a
          firstFragment: #F3
          returnType: E
          variable: <testLibrary>::@enum::E::@field::a
        isOriginVariable isStatic b
          reference: <testLibrary>::@enum::E::@getter::b
          firstFragment: #F5
          returnType: E
          variable: <testLibrary>::@enum::E::@field::b
        isOriginVariable isStatic c
          reference: <testLibrary>::@enum::E::@getter::c
          firstFragment: #F7
          returnType: E
          variable: <testLibrary>::@enum::E::@field::c
        isOriginVariable isStatic values
          reference: <testLibrary>::@enum::E::@getter::values
          firstFragment: #F9
          returnType: List<E>
          variable: <testLibrary>::@enum::E::@field::values
  topLevelVariables
    hasImplicitType hasInitializer isFinal isOriginDeclaration isStatic isTypeInferredFromInitializer vValue
      reference: <testLibrary>::@topLevelVariable::vValue
      firstFragment: #F11
      type: E
      getter: <testLibrary>::@getter::vValue
    hasImplicitType hasInitializer isFinal isOriginDeclaration isStatic isTypeInferredFromInitializer vValues
      reference: <testLibrary>::@topLevelVariable::vValues
      firstFragment: #F13
      type: List<E>
      getter: <testLibrary>::@getter::vValues
    hasImplicitType hasInitializer isFinal isOriginDeclaration isStatic isTypeInferredFromInitializer vIndex
      reference: <testLibrary>::@topLevelVariable::vIndex
      firstFragment: #F15
      type: int
      getter: <testLibrary>::@getter::vIndex
  getters
    isOriginVariable isStatic vValue
      reference: <testLibrary>::@getter::vValue
      firstFragment: #F12
      returnType: E
      variable: <testLibrary>::@topLevelVariable::vValue
    isOriginVariable isStatic vValues
      reference: <testLibrary>::@getter::vValues
      firstFragment: #F14
      returnType: List<E>
      variable: <testLibrary>::@topLevelVariable::vValues
    isOriginVariable isStatic vIndex
      reference: <testLibrary>::@getter::vIndex
      firstFragment: #F16
      returnType: int
      variable: <testLibrary>::@topLevelVariable::vIndex
''');
  }

  test_constExpr_pushReference_enum_method() async {
    var library = await buildLibrary(r'''
enum E { a }

final vToString = E.a.toString();
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      enums
        #F1 enum E (nameOffset:5) (firstTokenOffset:0) (offset:5)
          element: <testLibrary>::@enum::E
          fields
            #F2 hasImplicitType hasInitializer isConst isEnumConstant isOriginDeclaration isStatic a (nameOffset:9) (firstTokenOffset:9) (offset:9)
              element: <testLibrary>::@enum::E::@field::a
              constantInitializer2: expression_0
                TypeQualifiedConstructorInvocation
                  constructorReference: ConstructorReference2
                    qualifier: ConstructorQualifier
                      name: E @-1
                      element: <testLibrary>::@enum::E
                      type: E
                    element: <testLibrary>::@enum::E::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @0
                    rightParenthesis: ) @0
                  staticType: E
              constantInitializer: expression_1
                InstanceCreationExpression
                  constructorName: ConstructorName
                    type: NamedType
                      name: E @-1
                      element: <testLibrary>::@enum::E
                      type: E
                    element: <testLibrary>::@enum::E::@constructor::new
                  argumentList: ArgumentList
                    leftParenthesis: ( @0
                    rightParenthesis: ) @0
                  staticType: E
              inducedGetter: #F3
            #F4 isConst isOriginEnumValues isStatic values (nameOffset:<null>) (firstTokenOffset:<null>) (offset:5)
              element: <testLibrary>::@enum::E::@field::values
              constantInitializer2: expression_2
                ListLiteral
                  leftBracket: [ @0
                  elements2
                    UnqualifiedNameExpression
                      name: a @-1
                      resolution: GetterInvocationResolution
                        element: <testLibrary>::@enum::E::@getter::a
                        type: E
                      staticType: E
                  elements(v1)
                    SimpleIdentifier
                      token: a @-1
                      element: <testLibrary>::@enum::E::@getter::a
                      staticType: E
                  rightBracket: ] @0
                  staticType: List<E>
              inducedGetter: #F5
          constructors
            #F6 isConst isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:5)
              element: <testLibrary>::@enum::E::@constructor::new
              typeName: E
          getters
            #F3 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:9)
              element: <testLibrary>::@enum::E::@getter::a
              inducingVariable: #F2
            #F5 isComplete isOriginVariable isStatic values (nameOffset:<null>) (firstTokenOffset:<null>) (offset:5)
              element: <testLibrary>::@enum::E::@getter::values
              inducingVariable: #F4
      topLevelVariables
        #F7 hasImplicitType hasInitializer isFinal isOriginDeclaration isStatic vToString (nameOffset:20) (firstTokenOffset:20) (offset:20)
          element: <testLibrary>::@topLevelVariable::vToString
          inducedGetter: #F8
      getters
        #F8 isComplete isOriginVariable isStatic vToString (nameOffset:<null>) (firstTokenOffset:<null>) (offset:20)
          element: <testLibrary>::@getter::vToString
          inducingVariable: #F7
  enums
    isSimplyBounded enum E
      reference: <testLibrary>::@enum::E
      firstFragment: #F1
      supertype: Enum
      fields
        hasImplicitType hasInitializer isConst isEnumConstant isOriginDeclaration isStatic isTypeInferredFromInitializer a
          reference: <testLibrary>::@enum::E::@field::a
          firstFragment: #F2
          type: E
          constantInitializer2: expression_0
          constantInitializer: expression_1
          getter: <testLibrary>::@enum::E::@getter::a
        isConst isOriginEnumValues isStatic values
          reference: <testLibrary>::@enum::E::@field::values
          firstFragment: #F4
          type: List<E>
          constantInitializer2: expression_2
          getter: <testLibrary>::@enum::E::@getter::values
      constructors
        isConst isOriginImplicitDefault new
          reference: <testLibrary>::@enum::E::@constructor::new
          firstFragment: #F6
          superConstructor: dart:core::@class::Enum::@constructor::new
      getters
        isOriginVariable isStatic a
          reference: <testLibrary>::@enum::E::@getter::a
          firstFragment: #F3
          returnType: E
          variable: <testLibrary>::@enum::E::@field::a
        isOriginVariable isStatic values
          reference: <testLibrary>::@enum::E::@getter::values
          firstFragment: #F5
          returnType: List<E>
          variable: <testLibrary>::@enum::E::@field::values
  topLevelVariables
    hasImplicitType hasInitializer isFinal isOriginDeclaration isStatic isTypeInferredFromInitializer vToString
      reference: <testLibrary>::@topLevelVariable::vToString
      firstFragment: #F7
      type: String
      getter: <testLibrary>::@getter::vToString
  getters
    isOriginVariable isStatic vToString
      reference: <testLibrary>::@getter::vToString
      firstFragment: #F8
      returnType: String
      variable: <testLibrary>::@topLevelVariable::vToString
''');
  }

  test_constExpr_pushReference_field_simpleIdentifier() async {
    var library = await buildLibrary(r'''
class C {
  static const a = b;
  static const b = null;
}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          fields
            #F2 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:25) (firstTokenOffset:25) (offset:25)
              element: <testLibrary>::@class::C::@field::a
              constantInitializer2: expression_0
                UnqualifiedNameExpression
                  name: b @29
                  resolution: GetterInvocationResolution
                    element: <testLibrary>::@class::C::@getter::b
                    type: dynamic
                  staticType: dynamic
              constantInitializer: expression_1
                SimpleIdentifier
                  token: b @29
                  element: <testLibrary>::@class::C::@getter::b
                  staticType: dynamic
              inducedGetter: #F3
            #F4 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic b (nameOffset:47) (firstTokenOffset:47) (offset:47)
              element: <testLibrary>::@class::C::@field::b
              constantInitializer2: expression_2
                NullLiteral
                  literal: null @51
                  staticType: Null
              inducedGetter: #F5
          constructors
            #F6 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
          getters
            #F3 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:25)
              element: <testLibrary>::@class::C::@getter::a
              inducingVariable: #F2
            #F5 isComplete isOriginVariable isStatic b (nameOffset:<null>) (firstTokenOffset:<null>) (offset:47)
              element: <testLibrary>::@class::C::@getter::b
              inducingVariable: #F4
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      fields
        hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
          reference: <testLibrary>::@class::C::@field::a
          firstFragment: #F2
          type: dynamic
          constantInitializer2: expression_0
          constantInitializer: expression_1
          getter: <testLibrary>::@class::C::@getter::a
        hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer b
          reference: <testLibrary>::@class::C::@field::b
          firstFragment: #F4
          type: dynamic
          constantInitializer2: expression_2
          getter: <testLibrary>::@class::C::@getter::b
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F6
      getters
        isOriginVariable isStatic a
          reference: <testLibrary>::@class::C::@getter::a
          firstFragment: #F3
          returnType: dynamic
          variable: <testLibrary>::@class::C::@field::a
        isOriginVariable isStatic b
          reference: <testLibrary>::@class::C::@getter::b
          firstFragment: #F5
          returnType: dynamic
          variable: <testLibrary>::@class::C::@field::b
''');
  }

  test_constExpr_pushReference_staticMethod_simpleIdentifier() async {
    var library = await buildLibrary(r'''
class C {
  static const a = m;
  static m() {}
}
''');
    checkElementText(library, r'''
library
  reference: <testLibrary>
  fragments
    #F0 <testLibraryFragment>
      element: <testLibrary>
      classes
        #F1 class C (nameOffset:6) (firstTokenOffset:0) (offset:6)
          element: <testLibrary>::@class::C
          fields
            #F2 hasImplicitType hasInitializer isConst isOriginDeclaration isStatic a (nameOffset:25) (firstTokenOffset:25) (offset:25)
              element: <testLibrary>::@class::C::@field::a
              constantInitializer2: expression_0
                UnqualifiedNameExpression
                  name: m @29
                  resolution: ExecutableTearOffResolution
                    element: <testLibrary>::@class::C::@method::m
                    type: dynamic Function()
                  staticType: dynamic Function()
              constantInitializer: expression_1
                SimpleIdentifier
                  token: m @29
                  element: <testLibrary>::@class::C::@method::m
                  staticType: dynamic Function()
              inducedGetter: #F3
          constructors
            #F4 isOriginImplicitDefault new (nameOffset:<null>) (firstTokenOffset:<null>) (offset:6)
              element: <testLibrary>::@class::C::@constructor::new
              typeName: C
          getters
            #F3 isComplete isOriginVariable isStatic a (nameOffset:<null>) (firstTokenOffset:<null>) (offset:25)
              element: <testLibrary>::@class::C::@getter::a
              inducingVariable: #F2
          methods
            #F5 hasImplicitReturnType isComplete isOriginDeclaration isStatic m (nameOffset:41) (firstTokenOffset:34) (offset:41)
              element: <testLibrary>::@class::C::@method::m
  classes
    isSimplyBounded class C
      reference: <testLibrary>::@class::C
      firstFragment: #F1
      fields
        hasImplicitType hasInitializer isConst isOriginDeclaration isStatic isTypeInferredFromInitializer a
          reference: <testLibrary>::@class::C::@field::a
          firstFragment: #F2
          type: dynamic Function()
          constantInitializer2: expression_0
          constantInitializer: expression_1
          getter: <testLibrary>::@class::C::@getter::a
      constructors
        isOriginImplicitDefault new
          reference: <testLibrary>::@class::C::@constructor::new
          firstFragment: #F4
      getters
        isOriginVariable isStatic a
          reference: <testLibrary>::@class::C::@getter::a
          firstFragment: #F3
          returnType: dynamic Function()
          variable: <testLibrary>::@class::C::@field::a
      methods
        hasImplicitReturnType isOriginDeclaration isStatic m
          reference: <testLibrary>::@class::C::@method::m
          firstFragment: #F5
          returnType: dynamic
''');
  }

  // TODO(scheglov): This is duplicate.
  void _assertTypeStr(DartType type, String expected) {
    var typeStr = type.getDisplayString();
    expect(typeStr, expected);
  }
}

@reflectiveTest
class ConstElementTest_fromBytes extends ConstElementTest {
  @override
  bool get keepLinkingLibraries => false;
}

@reflectiveTest
class ConstElementTest_keepLinking extends ConstElementTest {
  @override
  bool get keepLinkingLibraries => true;
}
