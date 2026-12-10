// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(SortChildPropertiesLastTest);
  });
}

@reflectiveTest
class SortChildPropertiesLastTest extends LintRuleTest {
  @override
  bool get addFlutterPackageDep => true;

  @override
  String get lintRule => LintNames.sort_child_properties_last;

  test_annotation_childArgumentBeforeOtherArgument() async {
    await assertDiagnosticsFromMarkup(r'''
import 'package:flutter/widgets.dart';
class W extends StatelessWidget {
  final Widget? child;
  final int? x;
  const W({this.child, this.x});
}
@W([!child: Text('')!], x: 0)
void f() {}
''');
  }

  test_annotation_childArgumentLast() async {
    await assertNoDiagnostics(r'''
import 'package:flutter/widgets.dart';
class W extends StatelessWidget {
  final Widget? child;
  final int? x;
  const W({this.child, this.x});
}
@W(x: 0, child: Text(''))
void f() {}
''');
  }

  test_annotation_noArguments() async {
    await assertDiagnostics(
      r'''
import 'package:flutter/widgets.dart';
class W extends StatelessWidget {
  final Widget? child;
  final int? x;
  const W.named({this.child, this.x});
}
@W.named
void f() {}
''',
      [error(diag.noAnnotationConstructorArguments, 153, 8)],
    );
  }

  test_annotation_notConstructor() async {
    await assertNoDiagnostics(r'''
import 'package:flutter/widgets.dart';
class W extends StatelessWidget {
  final Widget? child;
  final int? x;
  const W({this.child, this.x});
}
const w = W(x: 0, child: Text(''));
@w
void f() {}
''');
  }

  test_annotation_notWidget() async {
    await assertNoDiagnostics(r'''
import 'package:flutter/widgets.dart';
class A {
  final Widget? child;
  final int? x;
  const A({this.child, this.x});
}
@A(child: Text(''), x: 0)
void f() {}
''');
  }

  test_childArgumentBeforeKeyArgument() async {
    await assertDiagnosticsFromMarkup(r'''
import 'package:flutter/widgets.dart';
void f() {
  SizedBox(
    [!child: Column()!],
    key: Key(''),
  );
}
''');
  }

  test_childArgumentOnly() async {
    await assertNoDiagnostics(r'''
import 'package:flutter/widgets.dart';
void f() {
  SizedBox(
    child: Column(),
  );
}
''');
  }

  test_childrenArgumentBeforeKeyArgument_insideOtherChildArgument() async {
    await assertDiagnosticsFromMarkup(r'''
import 'package:flutter/widgets.dart';
void f() {
  SizedBox(
    key: Key(''),
    child: SizedBox(
      child: Column(
        [!children: []!],
        key: Key(''),
      ),
    ),
  );
}
''');
  }

  test_keyArgumentBeforeChildArgument() async {
    await assertNoDiagnostics(r'''
import 'package:flutter/widgets.dart';
void f() {
  SizedBox(
    key: Key(''),
    child: Column(),
  );
}
''');
  }

  test_keyArgumentBeforeChildrenArgument() async {
    await assertNoDiagnostics(r'''
import 'package:flutter/widgets.dart';
void f() {
  SizedBox(
    key: Key(''),
    child: SizedBox(
      child: Column(
        key: Key(''),
        children: [],
      ),
    ),
  );
}
''');
  }

  test_keyArgumentThenChildArgumentThenClosureArgument() async {
    await assertNoDiagnostics(r'''
import 'package:flutter/material.dart';
void f() {
  RawMaterialButton(
    key: Key(''),
    child: SizedBox(
      child: Column(
        key: Key(''),
        children: [],
      ),
    ),
    onPressed: () {},
  );
}
''');
  }

  test_nestedChildren() async {
    // See https://dart-review.googlesource.com/c/sdk/+/161624.
    await assertDiagnosticsFromMarkup(r'''
import 'package:flutter/widgets.dart';
void f() {
  Column(
    /*[0*/children: [
      Column(
        /*[1*/children: [
          Text('a'),
        ]/*1]*/,
        key: Key(''),
      ),
      Text('b'),
      Text('c'),
      Text('d'),
    ]/*0]*/,
    key: Key(''),
  );
}
''');
  }
}
