// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'fix_processor.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ReplaceWithNotNullAwareBulkTest);
    defineReflectiveTests(ReplaceWithNotNullAwareLintTest);
    defineReflectiveTests(ReplaceWithNotNullAwareTest);
  });
}

@reflectiveTest
class ReplaceWithNotNullAwareBulkTest extends BulkFixProcessorTest {
  Future<void> test_notShortCircuit() async {
    await resolveTestCode('''
void f(A a) {
  a?.b?.c;
}
class A {
  A get b => this;
  A get c => this;
}
''');
    await assertHasFix('''
void f(A a) {
  a.b.c;
}
class A {
  A get b => this;
  A get c => this;
}
''');
  }

  Future<void> test_shortCircuit() async {
    await resolveTestCode('''
void f(A? a) {
  a?.b?.c?.d;
}
class A {
  A get b => this;
  A get c => this;
  A get d => this;
}
''');
    await assertHasFix('''
void f(A? a) {
  a?.b.c.d;
}
class A {
  A get b => this;
  A get c => this;
  A get d => this;
}
''');
  }
}

@reflectiveTest
class ReplaceWithNotNullAwareLintTest
    extends FixProcessorForBuiltInLintRuleTest {
  @override
  FixKind get kind => DartFixKind.replaceWithNotNullAware;

  @override
  String get lintCode =>
      LintNames.unnecessary_null_aware_operator_on_extension_on_nullable;

  Future<void> test_getter_extension() async {
    await resolveTestCode('''
extension on String? {
  int get foo => 0;
}
void f(String? s) {
  s?.foo;
}
''');
    await assertHasFix('''
extension on String? {
  int get foo => 0;
}
void f(String? s) {
  s.foo;
}
''');
  }

  Future<void> test_getter_extensionOverride() async {
    await resolveTestCode('''
extension E on String? {
  int get foo => 0;
}
void f(String? s) {
  E(s)?.foo;
}
''');
    await assertHasFix('''
extension E on String? {
  int get foo => 0;
}
void f(String? s) {
  E(s).foo;
}
''');
  }
}

@reflectiveTest
class ReplaceWithNotNullAwareTest extends FixProcessorForBuiltInDiagnosticTest {
  @override
  FixKind get kind => DartFixKind.replaceWithNotNullAware;

  Future<void> test_constructor_invocation() async {
    await resolveTestCode('''
class A {
  A.named();
}

void f() {
  A?.named();
}
''');
    await assertHasFix('''
class A {
  A.named();
}

void f() {
  A.named();
}
''');
  }

  Future<void> test_constructor_invocation_extension() async {
    await resolveTestCode('''
class A {}

extension E on A {
  factory named() => A();
}

void f() {
  E?.named();
}
''');
    await assertHasFix('''
class A {}

extension E on A {
  factory named() => A();
}

void f() {
  E.named();
}
''');
  }

  Future<void> test_constructor_invocation_new() async {
    await resolveTestCode('''
class A {}

void f() {
  A?.new();
}
''');
    await assertHasFix('''
class A {}

void f() {
  A.new();
}
''');
  }

  Future<void> test_constructor_tearOff() async {
    await resolveTestCode('''
class A {
  A.named();
}

void f() {
  A?.named;
}
''');
    await assertHasFix('''
class A {
  A.named();
}

void f() {
  A.named;
}
''');
  }

  Future<void> test_constructor_tearOff_new() async {
    await resolveTestCode('''
class A {}

void f() {
  A?.new;
}
''');
    await assertHasFix('''
class A {}

void f() {
  A.new;
}
''');
  }

  Future<void> test_getter_cascade() async {
    await resolveTestCode('''
void f(String s) {
  s?..length;
}
''');
    await assertHasFix('''
void f(String s) {
  s..length;
}
''');
  }

  Future<void> test_getter_simple() async {
    await resolveTestCode('''
void f(String s) {
  s?.length;
}
''');
    await assertHasFix('''
void f(String s) {
  s.length;
}
''');
  }

  Future<void> test_index_cascade() async {
    await resolveTestCode('''
void f(List<int> x) {
  x?..[0];
}
''');
    await assertHasFix('''
void f(List<int> x) {
  x..[0];
}
''');
  }

  Future<void> test_index_simple() async {
    await resolveTestCode('''
void f(List<int> x) {
  x?[0];
}
''');
    await assertHasFix('''
void f(List<int> x) {
  x[0];
}
''');
  }

  Future<void> test_method_cascade() async {
    await resolveTestCode('''
void f(String s) {
  s?..indexOf('a');
}
''');
    await assertHasFix('''
void f(String s) {
  s..indexOf('a');
}
''');
  }

  Future<void> test_method_simple() async {
    await resolveTestCode('''
void f(String s) {
  s?.indexOf('a');
}
''');
    await assertHasFix('''
void f(String s) {
  s.indexOf('a');
}
''');
  }

  Future<void> test_setter_cascade() async {
    await resolveTestCode('''
void f(C c) {
  c?..s = 0;
}
class C {
  set s(int x) {}
}
''');
    await assertHasFix('''
void f(C c) {
  c..s = 0;
}
class C {
  set s(int x) {}
}
''');
  }

  Future<void> test_setter_simple() async {
    await resolveTestCode('''
void f(C c) {
  c?.s = 0;
}
class C {
  set s(int x) {}
}
''');
    await assertHasFix('''
void f(C c) {
  c.s = 0;
}
class C {
  set s(int x) {}
}
''');
  }

  Future<void> test_shortCircuit() async {
    await resolveTestCode('''
class C {
  C a(C? c) => c?.b?.b ?? this;
  C get b => this;
}
''');

    await assertHasFix('''
class C {
  C a(C? c) => c?.b.b ?? this;
  C get b => this;
}
''');
  }

  Future<void> test_spread() async {
    await resolveTestCode('''
void f(List<int> x) {
  [...?x];
}
''');
    await assertHasFix('''
void f(List<int> x) {
  [...x];
}
''');
  }
}
