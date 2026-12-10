// Copyright (c) 2022, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'context_collection_resolution.dart';
import 'node_text_expectations.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(CastPatternResolutionTest);
    defineReflectiveTests(UpdateNodeTextExpectations);
  });
}

@reflectiveTest
class CastPatternResolutionTest extends PubPackageResolutionTest {
  test_annotationInType_ifCase() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(int _);
}

void f(Object? x) {
  if (x case var y as (@A(0) int,)) {
    y;
  }
}
''');
    var node = result.findNode.singleGuardedPattern.pattern;
    assertResolvedNodeText(node, r'''
CastPattern
  pattern: DeclaredVariablePattern
    keyword: var
    name: y
    declaredFragment: isPublic y@68
      element: hasImplicitType isPublic
        type: (int,)
    matchedValueType: (int,)
  asToken: as
  type: RecordTypeAnnotation
    leftParenthesis: (
    positionalFields
      RecordTypeAnnotationPositionalField
        metadata
          Annotation
            atSign: @
            expression: TypeQualifiedConstructorInvocation
              constructorReference: ConstructorReference2
                typeReference: ConstructorTypeReference
                  name: A
                  element: <testLibrary>::@class::A
                  type: A
                element: <testLibrary>::@class::A::@constructor::new
              argumentList: ArgumentList
                leftParenthesis: (
                arguments2
                  IntegerLiteral
                    literal: 0
                    correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::_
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
                  correspondingParameter: <testLibrary>::@class::A::@constructor::new::@formalParameter::_
                  staticType: int
              rightParenthesis: )
            element: <testLibrary>::@class::A::@constructor::new
        type: NamedType
          name: int
          element: dart:core::@class::int
          type: int
    rightParenthesis: )
    type: (int,)
  matchedValueType: Object?
''');
  }

  test_annotationInType_writeInAnnotation_ifCase() async {
    // The type is visited after the inner pattern, matching the order in which
    // the flow analysis pre-pass visits them (source order).
    await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(Object? _);
}

void f(Object? x) {
  int? i = 0;
  () => i;
  if (x case var y as (@A(i = null) int,)) {
//                        ^^^^^^^^
// [diag.constWithNonConstantArgument] Arguments of a constant creation must be constant expressions.
    y;
  }
}
''');
  }

  test_deadCode_ifCase_alwaysFails() async {
    // The cast always fails, so flow analysis considers the code after the
    // cast pattern to be unreachable. The type inherits the liveness of the
    // (reachable) cast pattern, so it isn't reported as dead code.
    await resolveTestCodeWithDiagnostics(r'''
void f(Null x) {
  if (x case _ as List<int>) {}
//           ^^^^^^^^^^^^^^
// [diag.castFromNullAlwaysFails] This cast always throws an exception because the expression always evaluates to 'null'.
//                ^^^^^^^^^
// [diag.patternNeverMatchesValueType] The matched value type 'Null' can never match the required type 'List<int>'.
//                           ^^
// [diag.deadCode] Dead code.
}
''');
  }

  test_deadCode_ifCase_annotatedType() async {
    // The inner pattern refutes the cast type, so flow analysis considers the
    // code after the cast pattern to be unreachable. The type (including the
    // annotation in it) inherits the liveness of the (reachable) cast pattern,
    // so it isn't reported as dead code.
    await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(int _);
}

void f(Object? x) {
  if (x case null as (@A(0) int,)) {}
//           ^^^^
// [diag.constantPatternNeverMatchesValueType] The matched value type '(int,)' can never be equal to this constant of type 'Null'.
//                                 ^^
// [diag.deadCode] Dead code.
  print('after');
}
''');
  }

  test_deadCode_ifCase_annotationWithDeadCode_innerCanMatch() async {
    // The inner pattern can match, so the code after it is reachable, and the
    // type is visited normally. So dead code inside an annotation in the type
    // is reported, as it would be for an annotation elsewhere.
    await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(int _);
}

void f(Object? x) {
  if (x case var y as (@A(true ? 1 : 2) int,)) {
//                                   ^
// [diag.deadCode] Dead code.
    y;
  }
}
''');
  }

  test_deadCode_ifCase_annotationWithDeadCode_innerCannotMatch() async {
    // The inner pattern refutes the cast type, so the code after it is
    // unreachable, and the type is visited with dead code tracking suppressed
    // (see `NullSafetyDeadCodeVerifier.withTrackingSuppressed`). So dead code
    // inside an annotation in the type isn't reported.
    await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(int _);
}

void f(Object? x) {
  if (x case null as (@A(true ? 1 : 2) int,)) {}
//           ^^^^
// [diag.constantPatternNeverMatchesValueType] The matched value type '(int,)' can never be equal to this constant of type 'Null'.
//                                            ^^
// [diag.deadCode] Dead code.
  print('after');
}
''');
  }

  test_deadCode_ifCase_forElementInAnnotation() async {
    // The annotation is invalid, but like the rest of the type, it inherits
    // the liveness of the (reachable) cast pattern, so the updater of the
    // `for` element in it isn't reported as dead code, even though flow
    // analysis considers the code after the inner pattern to be unreachable.
    await resolveTestCodeWithDiagnostics(r'''
class A {
  const A(Object? _);
}

void f(Object? x) {
  if (x case null as (@A([for (var i = 0; i < 1; i++) i]) int,)) {}
//           ^^^^
// [diag.constantPatternNeverMatchesValueType] The matched value type '(int,)' can never be equal to this constant of type 'Null'.
//                        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
// [diag.constEvalForElement] Constant expressions don't support 'for' elements.
//                                                               ^^
// [diag.deadCode] Dead code.
  print('after');
}
''');
  }

  test_deadCode_ifCase_functionType() async {
    await resolveTestCodeWithDiagnostics(r'''
void f(Object? x) {
  if (x case null as void Function()) {}
//           ^^^^
// [diag.constantPatternNeverMatchesValueType] The matched value type 'void Function()' can never be equal to this constant of type 'Null'.
//                                    ^^
// [diag.deadCode] Dead code.
  print('after');
}
''');
  }

  test_deadCode_ifCase_genericType_else() async {
    await resolveTestCodeWithDiagnostics(r'''
void f(Object? x) {
  if (x case null as List<int>) {
//           ^^^^
// [diag.constantPatternNeverMatchesValueType] The matched value type 'List<int>' can never be equal to this constant of type 'Null'.
// [diag.deadCode][column 33][length 5] Dead code.
  } else {
    print('else');
  }
  print('after');
}
''');
  }

  test_deadCode_ifCase_genericType_logicalOr() async {
    await resolveTestCodeWithDiagnostics(r'''
void f(Object? x) {
  if (x case null as List<int> || _) {
//           ^^^^
// [diag.constantPatternNeverMatchesValueType] The matched value type 'List<int>' can never be equal to this constant of type 'Null'.
    print('then');
  }
  print('after');
}
''');
  }

  test_deadCode_switchExpression() async {
    await resolveTestCodeWithDiagnostics(r'''
int f(Object? x) => switch (x) {
  null as void Function() => 1,
//^^^^
// [diag.constantPatternNeverMatchesValueType] The matched value type 'void Function()' can never be equal to this constant of type 'Null'.
//                           ^
// [diag.deadCode] Dead code.
  _ => 2,
};
''');
  }

  test_deadCode_switchStatement() async {
    await resolveTestCodeWithDiagnostics(r'''
void f(Object? x) {
  switch (x) {
    case null as void Function():
//       ^^^^
// [diag.constantPatternNeverMatchesValueType] The matched value type 'void Function()' can never be equal to this constant of type 'Null'.
      break;
//    ^^^^^^
// [diag.deadCode] Dead code.
    default:
      print('default');
  }
}
''');
  }

  test_ifCase() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(x) {
  if (x case var y as int) {}
//               ^
// [diag.unusedLocalVariable] The value of the local variable 'y' isn't used.
}
''');
    var node = result.findNode.singleGuardedPattern.pattern;
    assertResolvedNodeText(node, r'''
CastPattern
  pattern: DeclaredVariablePattern
    keyword: var
    name: y
    declaredFragment: isPublic y@29
      element: hasImplicitType isPublic
        type: int
    matchedValueType: int
  asToken: as
  type: NamedType
    name: int
    element: dart:core::@class::int
    type: int
  matchedValueType: dynamic
''');
  }

  test_switchCase() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(x) {
  const a = 0;
  switch (x) {
    case a as int:
      break;
  }
}
''');
    var node = result.findNode.singleGuardedPattern.pattern;
    assertResolvedNodeText(node, r'''
CastPattern
  pattern: ConstantPattern
    expression2: UnqualifiedNameExpression
      name: a
      resolution: VariableReadResolution
        element: a@20
        type: int
      staticType: int
    expression(v1): SimpleIdentifier
      token: a
      element: a@20
      staticType: int
    matchedValueType: int
  asToken: as
  type: NamedType
    name: int
    element: dart:core::@class::int
    type: int
  matchedValueType: dynamic
''');
  }

  test_variableDeclaration() async {
    var result = await resolveTestCodeWithDiagnostics(r'''
void f(x) {
  var (a as int) = x;
//     ^
// [diag.unusedLocalVariable] The value of the local variable 'a' isn't used.
}
''');
    var node = result.findNode.singlePatternVariableDeclaration;
    assertResolvedNodeText(node, r'''
PatternVariableDeclaration
  keyword: var
  pattern: ParenthesizedPattern
    leftParenthesis: (
    pattern: CastPattern
      pattern: DeclaredVariablePattern
        name: a
        declaredFragment: isPublic a@19
          element: hasImplicitType isPublic
            type: int
        matchedValueType: int
      asToken: as
      type: NamedType
        name: int
        element: dart:core::@class::int
        type: int
      matchedValueType: dynamic
    rightParenthesis: )
    matchedValueType: dynamic
  equals: =
  expression2: UnqualifiedNameExpression
    name: x
    resolution: VariableReadResolution
      element: <testLibrary>::@function::f::@formalParameter::x
      type: dynamic
    staticType: dynamic
  expression(v1): SimpleIdentifier
    token: x
    element: <testLibrary>::@function::f::@formalParameter::x
    staticType: dynamic
  patternTypeSchema: _
''');
  }
}
