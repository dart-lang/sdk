// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidNullChecksInEqualityOperatorsTest);
  });
}

@reflectiveTest
class AvoidNullChecksInEqualityOperatorsTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.avoid_null_checks_in_equality_operators;

  test_dynamicParameter_neNull() async {
    // https://github.com/dart-lang/linter/issues/2864
    await assertDiagnostics(
      r'''
class C {
  String foo = '';
  @override
  operator ==(dynamic other) {
    return other != null && other is C && foo == other.foo;
  }
}
''',
      [error(diag.nonNullableEqualsParameter, 52, 2)],
    );
  }

  test_dynamicParameter_propertyAccess() async {
    await assertDiagnostics(
      r'''
class C {
  String foo = '';
  @override
  operator ==(dynamic other) => other is C && foo == other.foo;
}
''',
      [error(diag.nonNullableEqualsParameter, 52, 2)],
    );
  }

  test_nonNullableParameter_neNull() async {
    // https://github.com/dart-lang/linter/issues/2864
    await assertDiagnostics(
      r'''
class C {
  String foo = '';
  @override
  operator ==(Object other) {
    return other != null && other is C && foo == other.foo;
  }
}
''',
      [error(diag.unnecessaryNullComparisonNeverNullTrue, 88, 7)],
    );
  }

  test_nullableParameter_eqeqNull_not() async {
    await assertDiagnostics(
      r'''
class C {
  String foo = '';
  @override
  operator ==(Object? other) =>
          !(other == null) && other is C && foo == other.foo;
}
''',
      [error(diag.nonNullableEqualsParameter, 52, 2), lint(85, 13)],
    );
  }

  test_nullableParameter_eqeqNull_not_parens() async {
    await assertDiagnostics(
      r'''
class C {
  String foo = '';
  @override
  operator ==(Object? other) =>
          !((other) == null) && (other) is C && foo == (other.foo);
}
''',
      [error(diag.nonNullableEqualsParameter, 52, 2), lint(85, 15)],
    );
  }

  test_nullableParameter_fieldComparisonOnLocal() async {
    await assertDiagnostics(
      r'''
class C {
  String foo;
  C(this.foo);
  @override
  operator ==(Object? other) {
    if (other is C) {
      var toCompare = other ?? C("");
      return toCompare.foo == foo;
    }
    return false;
  }

}
''',
      [
        error(diag.nonNullableEqualsParameter, 62, 2),
        lint(126, 14),
        error(diag.deadCode, 132, 8),
        error(diag.deadNullAwareExpression, 135, 5),
      ],
    );
  }

  test_nullableParameter_neNull() async {
    await assertDiagnostics(
      r'''
class C {
  String foo = '';
  @override
  operator ==(Object? other) =>
          other != null && other is C && foo == other.foo;
}
''',
      [error(diag.nonNullableEqualsParameter, 52, 2), lint(83, 13)],
    );
  }

  test_nullableParameter_nullAwareMethodInvocation() async {
    await assertDiagnostics(
      r'''
class C {
  @override
  operator ==(Object? other) => other?.toString() == '';
}
''',
      [error(diag.nonNullableEqualsParameter, 33, 2), lint(54, 17)],
    );
  }

  test_nullableParameter_nullAwarePropertyAccess() async {
    await assertDiagnostics(
      r'''
class C {
  String foo = '';
  @override
  operator ==(Object? other) => other is C && foo == other?.foo;
}
''',
      [
        error(diag.nonNullableEqualsParameter, 52, 2),
        lint(94, 10),
        error(diag.invalidNullAwareOperator, 99, 2),
      ],
    );
  }

  test_nullableParameter_nullAwarePropertyAssignment() async {
    await assertDiagnostics(
      r'''
extension on Object {
  set foo(int value) {}
}
class C {
  @override
  operator ==(Object? other) {
    other?.foo = 0;
    return true;
  }
}
''',
      [error(diag.nonNullableEqualsParameter, 81, 2), lint(105, 10)],
    );
  }

  test_nullableParameter_nullEqEq() async {
    await assertDiagnostics(
      r'''
class C {
  @override
  operator ==(Object? other) => null == other;
}
''',
      [error(diag.nonNullableEqualsParameter, 33, 2), lint(54, 13)],
    );
  }
}
