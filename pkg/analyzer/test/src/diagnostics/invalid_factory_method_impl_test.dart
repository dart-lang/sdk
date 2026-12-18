// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../dart/resolution/context_collection_resolution.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(InvalidFactoryMethodImplTest);
  });
}

@reflectiveTest
class InvalidFactoryMethodImplTest extends PubPackageResolutionTest {
  @override
  void setUp() {
    super.setUp();
    writeTestPackageConfigWithMeta();
  }

  test_abstract() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
abstract class Stateful {
  @factory
  State createState();
}
class State { }
''');
  }

  test_badReturn() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
class Stateful {
  State _s = new State();

  @factory
  State createState() => _s;
//      ^^^^^^^^^^^
// [diag.invalidFactoryMethodImpl] Factory method 'createState' doesn't return a newly allocated object.
}
class State { }
''');
  }

  test_badReturn_extensionType() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
extension type E(int i) {
  @factory
  Object create() {
//       ^^^^^^
// [diag.invalidFactoryMethodImpl] Factory method 'create' doesn't return a newly allocated object.
    return i;
  }  
}
''');
  }

  test_block() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
class Stateful {
  @factory
  State createState() {
    return new State();
  }
}
class State { }
''');
  }

  test_block_extensionType() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
extension type E(int i) {
  @factory
  Object create() {
    return Object();
  }  
}
''');
  }

  test_block_returnNull() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
class Stateful {
  @factory
  State createState() {
    return State();
  }
}
class State { }
''');
  }

  test_block_switchExpression_allNew() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
class Factory {
  @factory
  C createC(int x) {
    return switch (x) {
      0 => C(),
      _ => C(),
    };
  }
}
class C {}
''');
  }

  test_expr() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
class Stateful {
  @factory
  State createState() => new State();
}
class State { }
''');
  }

  test_expr_dotShorthand() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
class Factory {
  @factory
  C createC() => .new();
}
class C {}
''');
  }

  test_expr_parenthesized() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
class Factory {
  @factory
  C createC() => (C());
}
class C {}
''');
  }

  test_expr_returnNull() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
class Stateful {
  @factory
  State createState() => State();
}
class State { }
''');
  }

  test_expr_switchExpression_allNew() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
class Factory {
  @factory
  C createC(int x) => switch (x) {
    0 => C(),
    _ => C(),
  };
}
class C {}
''');
  }

  test_expr_switchExpression_badCase() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
class Factory {
  final C c = C();

  @factory
  C createC(int x) => switch (x) {
//  ^^^^^^^
// [diag.invalidFactoryMethodImpl] Factory method 'createC' doesn't return a newly allocated object.
    0 => C(),
    _ => c,
  };
}
class C {}
''');
  }

  test_expr_switchExpression_dotShorthand() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
class Factory {
  @factory
  C createC(int x) => switch (x) {
    0 => .new(),
    _ => C(),
  };
}
class C {}
''');
  }

  test_expr_switchExpression_nested_allNew() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
class Factory {
  @factory
  C createC(int x, int y) => switch (x) {
    0 => switch (y) {
      0 => C(),
      _ => C(),
    },
    _ => C(),
  };
}
class C {}
''');
  }

  test_expr_switchExpression_nested_badCase() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
class Factory {
  final C c = C();

  @factory
  C createC(int x, int y) => switch (x) {
//  ^^^^^^^
// [diag.invalidFactoryMethodImpl] Factory method 'createC' doesn't return a newly allocated object.
    0 => switch (y) {
      0 => C(),
      _ => c,
    },
    _ => C(),
  };
}
class C {}
''');
  }

  test_expr_switchExpression_nullCase() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
class Factory {
  @factory
  C? createC(int x) => switch (x) {
    0 => C(),
    _ => null,
  };
}
class C {}
''');
  }

  test_expr_switchExpression_parenthesizedCase() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
class Factory {
  @factory
  C createC(int x) => switch (x) {
    0 => (C()),
    _ => C(),
  };
}
class C {}
''');
  }

  test_expr_switchExpression_throwCase() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
class Factory {
  @factory
  C createC(int x) => switch (x) {
    0 => C(),
    _ => throw ArgumentError(),
  };
}
class C {}
''');
  }

  test_noReturnType() async {
    // Null return types will get flagged elsewhere, no need to pile on here.
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
class Stateful {
  @factory
  createState() {
    return new Stateful();
  }
}
''');
  }

  test_subclass() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';
abstract class Stateful {
  @factory
  State createState();
}
class MyThing extends Stateful {
  @override
  State createState() {
    print('my state');
    return new MyState();
  }
}
class State { }
class MyState extends State { }
''');
  }

  test_voidReturn() async {
    await resolveTestCodeWithDiagnostics(r'''
import 'package:meta/meta.dart';

class Stateful {
  @factory
  void createState() {}
//     ^^^^^^^^^^^
// [diag.invalidFactoryMethodDecl] Factory method 'createState' must have a return type.
}
''');
  }
}
