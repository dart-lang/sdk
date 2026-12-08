// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(CloseSinksTest);
  });
}

@reflectiveTest
class CloseSinksTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.close_sinks;

  test_extensionType_implementsSink_closed() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
void f(IOSink sink) {
  E e = E(sink);
  e.close();
}
extension type E(IOSink _s) implements IOSink {}
''');
  }

  test_extensionType_implementsSink_notClosed() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:io';
void f(IOSink sink) {
  E [!e = E(sink)!];
}
extension type E(IOSink _s) implements IOSink {}
''');
  }

  test_field_closed() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
class C {
  IOSink _sink;

  C(this._sink);

  void init() {
    _sink = File('').openWrite();
  }

  void dispose() {
    _sink.close();
  }
}
''');
  }

  test_field_closed_cascadeOnThis() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
class C {
  IOSink sink = File('').openWrite();

  void m() {
    this..sink.close();
  }
}
''');
  }

  test_field_closed_explicitThis() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
class C {
  IOSink _sink;

  C(this._sink);

  void m1(filename) {
    _sink = File(filename).openWrite();
  }

  void m2(filename) {
    this._sink.close();
  }
}
''');
  }

  test_field_initializedFromExistingSink_notClosed() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
class C {
  // ignore: unused_field
  late IOSink _sink;

  void m(IOSink sink) {
    _sink = sink;
  }
}
''');
  }

  test_field_initializedFromExistingSink_notClosed_cascadeOnThis() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
class C {
  // ignore: unused_field
  late IOSink _sink;

  void m(IOSink sink) {
    this.._sink = sink;
  }
}
''');
  }

  test_field_initializedFromExistingSink_notClosed_explicitThis() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
class C {
  // ignore: unused_field
  late IOSink _sink;

  void m(IOSink sink) {
    this._sink = sink;
  }
}
''');
  }

  test_field_initializedFromExistingSink_notClosed_explicitThis_fieldFormalParameter() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
class C {
  // ignore: unused_field
  IOSink _sink;

  C(this._sink);

  void m(IOSink sink) {
    this._sink = sink;
  }
}
''');
  }

  test_field_initializedFromExistingSink_notClosed_parenthesizedThis() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
class C {
  // ignore: unused_field
  late IOSink _sink;

  void m(IOSink sink) {
    (this)._sink = sink;
  }
}
''');
  }

  test_field_initializedInConstructorInitializer_fromExistingSink() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
class C {
  // ignore: unused_field
  final IOSink _sink;

  C(IOSink sink) : this._sink = sink;
}
''');
  }

  test_field_initializedInConstructorInitializer_inPrimaryConstructor_fromExistingSink() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
class C(IOSink sink) {
  // ignore: unused_field
  final IOSink _sink;

  this : this._sink = sink;
}
''');
  }

  test_field_initializedInFieldFormalParameter_inPrimaryConstructor_notClosed() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
class C(this._sink) {
  // ignore: unused_field
  late IOSink _sink;
  void init() {
    _sink = File('').openWrite();
  }
}
''');
  }

  test_field_initializedInFieldFormalParameter_notClosed() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
class C {
  // ignore: unused_field
  final IOSink _sink;

  C(this._sink);
}
''');
  }

  test_field_initializedInMethod_notClosed() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:io';
class C {
  // ignore: unused_field
  late IOSink [!_sink!];
  void init() {
    _sink = File('').openWrite();
  }
}
''');
  }

  test_field_initializedInMethod_originPrimaryConstructor_notClosed() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:io';
// ignore: unused_field_from_primary_constructor
class C([!var IOSink _sink!]) {
  void init() {
    _sink = File('').openWrite();
  }
}
''');
  }

  test_field_initializedInMethod_withPrimaryConstructor_notClosed() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:io';
class C() {
  // ignore: unused_field
  late IOSink [!_sink!];
  void init() {
    _sink = File('').openWrite();
  }
}
''');
  }

  test_field_originPrimaryConstructor_closed() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
class C(var IOSink _sink) {
  void init() {
    _sink = File('').openWrite();
  }

  void dispose() {
    _sink.close();
  }
}
''');
  }

  test_field_sameNameAsAssignedProperty_cascade() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:io';
class A {
  IOSink [!sink = File('').openWrite()!];
}
class B {
  IOSink? sink;
}
void f(B b, IOSink other) {
  b..sink = other;
}
''');
  }

  test_field_sameNameAsAssignedProperty_parenthesizedReceiver() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:io';
class A {
  IOSink [!sink = File('').openWrite()!];
}
class B {
  IOSink? sink;
}
void f(B b, IOSink other) {
  (b).sink = other;
}
''');
  }

  test_field_sameNameAsAssignedProperty_simpleReceiver() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:io';
class A {
  IOSink [!sink = File('').openWrite()!];
}
class B {
  IOSink? sink;
}
void f(B b, IOSink other) {
  b.sink = other;
}
''');
  }

  test_localVariable_assigned_compound() async {
    await assertNoDiagnostics(r'''
void f(S other) {
  var sink = S();
  sink += other;
}
class S implements Sink<int> {
  @override
  void close() {}
  S operator +(Object other) => this;
}
''');
  }

  test_localVariable_assigned_ifNull() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
void f(IOSink? other) {
  IOSink? sink = g();
  sink ??= other;
}
IOSink? g() => null;
''');
  }

  test_localVariable_closed() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
void f() {
  IOSink sink = File('').openWrite();
  sink.close();
}
''');
  }

  test_localVariable_closed_inInitializer_cascade() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
void f() {
  var sink = File('').openWrite()..close();
  sink.toString();
}
''');
  }

  test_localVariable_closed_inInitializer_importPrefixed() async {
    // Known false negative: the unrelated `prefix.close()` is matched by
    // name, so the unclosed `sink` is not reported.
    // See https://github.com/dart-lang/sdk/issues/65178.
    newFile('$testPackageLibPath/a.dart', r'''
int close() => 0;
''');
    await assertNoDiagnostics(r'''
import 'dart:io';
import 'a.dart' as prefix;
void f() {
  var sink = g(prefix.close());
  sink.toString();
}
IOSink g(int i) => throw 0;
''');
  }

  test_localVariable_inFunction_notInitialized() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:io';
void someFunction() {
  IOSink [!sink!];
}
''');
  }

  test_localVariable_inMethod_returned_notClosed() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
class C {
  IOSink m(String filename) {
    IOSink sink = File(filename).openWrite();
    return sink;
  }
}
''');
  }

  test_localVariable_passedToCascadeMethod() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
void f(C c) {
  var sink = File('').openWrite();
  c..m(sink);
}
class C {
  void m(IOSink sink) {}
}
''');
  }

  test_localVariable_passedToFunction() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
void f() {
  var sink = File('').openWrite();
  g(sink);
}
void g(IOSink sink) {}
''');
  }

  test_localVariable_passedToImportPrefixedFunction() async {
    newFile('$testPackageLibPath/a.dart', r'''
void g(Object o) {}
''');
    await assertNoDiagnostics(r'''
import 'dart:io';
import 'a.dart' as prefix;
void f() {
  var sink = File('').openWrite();
  prefix.g(sink);
}
''');
  }

  test_localVariable_passedToMethod() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
void f(C c) {
  var sink = File('').openWrite();
  c.m(sink);
}
class C {
  void m(IOSink sink) {}
}
''');
  }

  test_localVariable_sameNameAsAssignedProperty_cascade() async {
    await assertDiagnosticsFromMarkup(r'''
import 'dart:io';
class B {
  IOSink? sink;
}
void f(B b, IOSink other) {
  IOSink [!sink = File('').openWrite()!];
  b..sink = other;
}
''');
  }

  test_socket_destroyed() async {
    await assertNoDiagnostics(r'''
import 'dart:io';
class C {
  Socket _socket;

  C(this._socket);

  Future m1() async {
    _socket = await Socket.connect(null /*address*/, 1234);
  }

  void m2() {
    _socket.destroy();
  }
}
''');
  }
}
