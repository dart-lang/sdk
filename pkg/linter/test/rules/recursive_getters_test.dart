// Copyright (c) 2022, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(RecursiveGettersTest);
  });
}

@reflectiveTest
class RecursiveGettersTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.recursive_getters;

  test_cascadeOnOtherInstance() async {
    // Every cascade section is skipped, so this test would also pass for the
    // recursive `this..a`, see `test_cascadeOnThis_sameGetter`.
    await assertNoDiagnostics(r'''
class C {
  C get a => other..a;
  C get other => C();
}
''');
  }

  test_cascadeOnThis_otherGetter() async {
    // Every cascade section is skipped, so this test would also pass for the
    // recursive `this..a`, see `test_cascadeOnThis_sameGetter`.
    await assertNoDiagnostics(r'''
class C {
  C get a => this..b;
  C get b => C();
}
''');
  }

  test_cascadeOnThis_sameGetter() async {
    // Known false negative: a cascade section is a `PropertyAccess` with no
    // `target`, and the rule skips every `PropertyAccess` whose target is not
    // `this`, so `this..a` is not reported.
    // See https://github.com/dart-lang/sdk/issues/65178.
    await assertNoDiagnostics(r'''
class C {
  C get a => this..a;
}
''');
  }

  /// https://github.com/dart-lang/linter/issues/3706
  test_constList_expressionFunctionBody() async {
    var listContents = StringBuffer();
    for (var i = 0; i < 100000; ++i) {
      listContents.write('"foo", ');
    }
    await assertNoDiagnostics('''
List<String> get strings => const <String>[$listContents];
''');
  }

  test_constMap_expressionFunctionBody() async {
    var mapContents = StringBuffer();
    for (var i = 0; i < 100000; ++i) {
      mapContents.write('$i : "foo", ');
    }
    await assertNoDiagnostics('''
Map<int, String> get strings => const <int, String>{$mapContents};
''');
  }

  /// https://github.com/dart-lang/linter/issues/3706
  test_constSet_expressionFunctionBody() async {
    var setContents = StringBuffer();
    for (var i = 0; i < 100000; ++i) {
      setContents.write('"foo$i", ');
    }
    await assertNoDiagnostics('''
Set<String> get strings => const <String>{$setContents};
''');
  }

  test_dotShorthand() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  static C get f => .[!f!];
}
''');
  }

  test_instanceGetter_blockBody_nonRecursive() async {
    await assertNoDiagnostics(r'''
class C {
  int _f = 0;
  int get f {
    return _f;
  }
}
''');
  }

  test_instanceGetter_blockBody_recursiveWithImplicitThis() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  int get f {
    return [!f!];
  }
}
''');
  }

  test_instanceGetter_expressionBody_innerRecursiveCall() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  int get f => p([!f!]);
}
int p(int arg) => 0;
''');
  }

  test_instanceGetter_expressionBody_nonRecursive() async {
    await assertNoDiagnostics(r'''
class C {
  int _f = 0;
  int get f => _f;
}
''');
  }

  test_instanceGetter_expressionBody_recursiveWithExplicitThis() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  int get f => this.[!f!];
}
''');
  }

  test_instanceGetter_expressionBody_recursiveWithImplicitThis() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  int get f => [!f!];
}
''');
  }

  test_instanceGetter_recursiveCallOnOtherInstance() async {
    await assertNoDiagnostics(r'''
class C {
  C? _parent;
  C? get ancestor => _parent?.ancestor;
}
''');
  }

  test_method_recursive() async {
    await assertNoDiagnostics(r'''
class C {
  int m() => m();
}
''');
  }

  /// https://github.com/dart-lang/linter/issues/586
  test_nestedReference() async {
    await assertNoDiagnostics(r'''
class Nested {
  final Nested _parent;
  Nested(this._parent);
  Nested get ancestor => _parent.ancestor;
}
''');
  }

  test_nestedReference_property() async {
    await assertNoDiagnostics(r'''
class Nested {
  final Nested target;
  Nested(this.target);
  bool get isFoo {
    var self = this;
    return self.target.isFoo;
  }
}
''');
  }

  test_receiverOfProperty() async {
    // Known false negative: the rule skips every identifier whose parent is a
    // `PrefixedIdentifier`, including the prefix `f` in `f.hashCode`, not only
    // the identifier `f` in `other.f`.
    // See https://github.com/dart-lang/sdk/issues/65178.
    await assertNoDiagnostics(r'''
class C {
  int get f => f.hashCode;
}
''');
  }

  test_receiverOfProperty_inClosure() async {
    // Known false negative: the rule skips every identifier whose parent is a
    // `PrefixedIdentifier`, including the prefix `f` in `f.hashCode`. The
    // closure is not the reason, see `test_referenceInClosure`.
    // See https://github.com/dart-lang/sdk/issues/65178.
    await assertNoDiagnostics(r'''
class C {
  int get f => g(() => f.hashCode);
  int g(int Function() h) => 0;
}
''');
  }

  test_receiverOfProperty_inLocalFunction() async {
    // Known false negative: the rule skips every identifier whose parent is a
    // `PrefixedIdentifier`, including the prefix `f` in `f.hashCode`. The
    // local function is not the reason, see `test_referenceInLocalFunction`.
    // See https://github.com/dart-lang/sdk/issues/65178.
    await assertNoDiagnostics(r'''
class C {
  int get f {
    int g() => f.hashCode;
    g;
    return 0;
  }
}
''');
  }

  test_referenceInClosure() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  int get f => g(() => [!f!]);
  int g(int Function() h) => 0;
}
''');
  }

  test_referenceInListLiteral() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  List<int> get f => [1, 2, ...[!f!]];
}
''');
  }

  test_referenceInLocalFunction() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  int get f {
    int g() => [!f!];
    g;
    return 0;
  }
}
''');
  }

  test_referenceInMapLiteral() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  Map<int, int> get f => {}..addAll([!f!]);
}
''');
  }

  test_referenceInMethodCall() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  int get f {
    print([!f!]);
    return 0;
  }
}
''');
  }

  test_simpleGetter() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  int get f => [!f!];
}
''');
  }

  test_simpleGetter_thisPrefix() async {
    await assertDiagnosticsFromMarkup(r'''
class C {
  int get f => this.[!f!];
}
''');
  }

  test_staticMemberReference() async {
    await assertNoDiagnostics(r'''
class C {
  static final c = C();
  int get f => c.f;
}
''');
  }

  test_topLevelGetter_blockBody_nonRecursive() async {
    await assertNoDiagnostics(r'''
int _f = 1;
int get f {
  return _f;
}
''');
  }

  test_topLevelGetter_blockBody_recursiveCall() async {
    await assertDiagnosticsFromMarkup(r'''
int get f {
  return [!f!];
}
''');
  }

  test_topLevelGetter_expressionBody_nonRecursive() async {
    await assertNoDiagnostics(r'''
int _f = 1;
int get f => _f;
''');
  }

  test_topLevelGetter_expressionBody_recursiveCall() async {
    await assertDiagnosticsFromMarkup(r'''
int get f => [!f!];
''');
  }

  test_topLevelGetter_innerRecursiveCall() async {
    await assertDiagnosticsFromMarkup(r'''
int? _f = 1;
int get f => _f == null ? 0 : [!f!];
''');
  }
}
