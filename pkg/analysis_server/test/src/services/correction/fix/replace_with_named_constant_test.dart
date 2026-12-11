// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'fix_processor.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ReplaceWithNamedConstantTest);
  });
}

@reflectiveTest
class ReplaceWithNamedConstantTest extends FixProcessorForBuiltInLintRuleTest {
  @override
  FixKind get kind => DartFixKind.useNamedConstants;

  @override
  String get lintCode => LintNames.use_named_constants;

  Future<void> test_afterQuestion() async {
    await resolveTestCode('''
C? f(bool b) => b?const C(0):null;

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');

    await assertHasFix('''
C? f(bool b) => b?C.zero:null;

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');
  }

  Future<void> test_annotation() async {
    await resolveTestCode('''
@C(0)
void f() {}

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');

    await assertHasFix('''
@C.zero
void f() {}

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');
  }

  Future<void> test_annotation_prefixed() async {
    newFile('$testPackageLibPath/a.dart', '''
class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');
    await resolveTestCode('''
import 'a.dart' as p;

@p.C(0)
void f() {}
''');
    await assertHasFix('''
import 'a.dart' as p;

@p.C.zero
void f() {}
''');
  }

  Future<void> test_beforeIs() async {
    await resolveTestCode('''
bool f() => const C(0)is C;

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');

    await assertHasFix('''
bool f() => C.zero is C;

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''', filter: lintNameFilter(LintNames.use_named_constants));
  }

  Future<void> test_constantPattern_beforeWhen() async {
    await resolveTestCode('''
bool f(C c) => switch (c) {
  const C(0)when true => true,
  _ => false,
};

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');

    await assertHasFix('''
bool f(C c) => switch (c) {
  C.zero when true => true,
  _ => false,
};

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');
  }

  Future<void> test_constantPattern_beforeWhen_space() async {
    await resolveTestCode('''
bool f(C c) => switch (c) {
  const C(0) when true => true,
  _ => false,
};

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');

    await assertHasFix('''
bool f(C c) => switch (c) {
  C.zero when true => true,
  _ => false,
};

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');
  }

  Future<void> test_constantPattern_comment() async {
    await resolveTestCode('''
void f(C c) {
  if (c case const /* zero */ C(0)) {}
}

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');

    await assertHasFix('''
void f(C c) {
  if (c case /* zero */ C.zero) {}
}

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');
  }

  Future<void> test_constantPattern_dotShorthand() async {
    await resolveTestCode('''
void f(C c) {
  if (c case const .new(0)) {}
}

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');

    await assertHasFix('''
void f(C c) {
  if (c case .zero) {}
}

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');
  }

  Future<void> test_constantPattern_ifCase() async {
    await resolveTestCode('''
void f(C c) {
  if (c case const C(0)) {}
}

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');

    await assertHasFix('''
void f(C c) {
  if (c case C.zero) {}
}

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');
  }

  Future<void> test_constantPattern_parenthesized() async {
    await resolveTestCode('''
void f(C c) {
  if (c case const (C(0))) {}
}

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');

    await assertHasFix('''
void f(C c) {
  if (c case const (C.zero)) {}
}

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');
  }

  Future<void> test_constantPattern_prefixed() async {
    newFile('$testPackageLibPath/a.dart', '''
class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');
    await resolveTestCode('''
import 'a.dart' as p;

void f(p.C c) {
  switch (c) {
    case const p.C(0):
  }
}
''');

    await assertHasFix('''
import 'a.dart' as p;

void f(p.C c) {
  switch (c) {
    case p.C.zero:
  }
}
''');
  }

  Future<void> test_dotShorthand() async {
    await resolveTestCode('''
final C value = const .new(0);

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');

    await assertHasFix('''
final C value = .zero;

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');
  }

  Future<void> test_dotShorthand_afterParenthesis() async {
    await resolveTestCode('''
C f() => (const .new(0));

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');

    await assertHasFix('''
C f() => (.zero);

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');
  }

  Future<void> test_dotShorthand_afterQuestion() async {
    await resolveTestCode('''
C? f(bool b) => b?const .new(0):null;

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');

    await assertHasFix('''
C? f(bool b) => b? .zero:null;

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');
  }

  Future<void> test_dotShorthand_afterQuestion_space() async {
    await resolveTestCode('''
C? f(bool b) => b ? const .new(0) : null;

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');

    await assertHasFix('''
C? f(bool b) => b ? .zero : null;

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');
  }

  Future<void> test_prefixed() async {
    newFile('$testPackageLibPath/a.dart', '''
class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');
    await resolveTestCode('''
import 'a.dart' as p;

final value = const p.C(0);
''');

    await assertHasFix('''
import 'a.dart' as p;

final value = p.C.zero;
''');
  }

  Future<void> test_typeAlias() async {
    await resolveTestCode('''
typedef D = C;

final value = const D(0);

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');

    await assertHasFix('''
typedef D = C;

final value = D.zero;

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');
  }

  Future<void> test_use_named_constant() async {
    await resolveTestCode('''
final value = const C(0);

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');

    await assertHasFix('''
final value = C.zero;

class C {
  static const C zero = C(0);
  final int f;
  const C(this.f);
}
''');
  }
}
