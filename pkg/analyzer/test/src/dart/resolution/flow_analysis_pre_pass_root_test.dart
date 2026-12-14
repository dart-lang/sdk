// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_fe_analyzer_shared/src/flow_analysis/flow_analysis_pre_pass.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/src/dart/element/element.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'context_collection_resolution.dart';

main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(FlowAnalysisPrePassRootTest);
  });
}

/// Tests that the flow analysis pre-pass for a declaration visits exactly the
/// parts of the declaration that are analyzed while flow analysis is active
/// for it.
///
/// Metadata (and, for some declarations, the return type, type parameters,
/// or type arguments) is resolved outside of the declaration's flow analysis
/// root, so reads in closures there must not be recorded in the declaration's
/// pre-pass. Each test puts a closure that reads its parameter `e` somewhere
/// in a declaration, and checks whether the read is recorded in the
/// declaration's pre-pass.
@reflectiveTest
class FlowAnalysisPrePassRootTest extends PubPackageResolutionTest {
  @override
  bool get retainDataForTesting => true;

  test_constructor_formalParameter() async {
    await _assertReads(
      '''
class C {
  C(@A((e) => e) int x);
}
''',
      'C(',
      isRead: true,
    );
  }

  test_constructor_metadata() async {
    await _assertReads(
      '''
class C {
  @A((e) => e)
  C();
}
''',
      'C()',
      isRead: false,
    );
  }

  test_enumConstant_metadata() async {
    await _assertReads(
      '''
enum E {
  @A((e) => e)
  v(0);
  const E(int _);
}
''',
      'v(0)',
      isRead: false,
    );
  }

  test_enumConstant_typeArgument() async {
    await _assertReads(
      '''
enum E<T> {
  v<(@A((e) => e) int,)>(0);
  const E(int _);
}
''',
      'v<',
      isRead: false,
    );
  }

  test_method_formalParameter() async {
    await _assertReads(
      '''
class C {
  void m(@A((e) => e) int x) {}
}
''',
      'm(',
      isRead: true,
    );
  }

  test_method_metadata() async {
    await _assertReads(
      '''
class C {
  @A((e) => e)
  void m() {}
}
''',
      'm()',
      isRead: false,
    );
  }

  test_method_returnType() async {
    await _assertReads(
      '''
class C {
  (@A((e) => e) int,) m() => (0,);
}
''',
      'm()',
      isRead: false,
    );
  }

  test_method_typeParameter() async {
    await _assertReads(
      '''
class C {
  void m<@A((e) => e) T>() {}
}
''',
      'm<',
      isRead: false,
    );
  }

  test_primaryConstructorBody_metadata() async {
    await _assertReads(
      '''
class C() {
  @A((e) => e)
  this {}
}
''',
      'this {}',
      isRead: false,
    );
  }

  test_topLevelFunction_formalParameter() async {
    await _assertReads(
      '''
void f(@A((e) => e) int x) {}
''',
      'f(',
      isRead: true,
    );
  }

  test_topLevelFunction_metadata() async {
    await _assertReads(
      '''
@A((e) => e)
void f() {}
''',
      'f()',
      isRead: false,
    );
  }

  test_topLevelFunction_returnType() async {
    await _assertReads(
      '''
(@A((e) => e) int,) f() => (0,);
''',
      'f()',
      isRead: false,
    );
  }

  test_topLevelFunction_typeParameter() async {
    await _assertReads(
      '''
void f<@A((e) => e) T>() {}
''',
      'f<',
      isRead: true,
    );
  }

  test_topLevelGetter_metadata() async {
    await _assertReads(
      '''
@A((e) => e)
int get g => 0;
''',
      'g =>',
      isRead: false,
    );
  }

  test_topLevelGetter_recoveryFormalParameters() async {
    await _assertReads(
      '''
int get g(@A((e) => e) int x) => 0;
''',
      'g(',
      isRead: false,
    );
  }

  test_topLevelSetter_formalParameter() async {
    await _assertReads(
      '''
set s(@A((e) => e) int _) {}
''',
      's(',
      isRead: true,
    );
  }

  test_topLevelSetter_metadata() async {
    await _assertReads(
      '''
@A((e) => e)
set s(int _) {}
''',
      's(',
      isRead: false,
    );
  }

  /// Resolves [code] (preceded by a declaration of the annotation class `A`),
  /// and checks whether the pre-pass for the innermost declaration containing
  /// [search] records a read of `e`.
  Future<void> _assertReads(
    String code,
    String search, {
    required bool isRead,
  }) async {
    var result = await resolveTestCode('''
class A {
  const A(Object? _);
}
$code''');
    var offset = result.content.indexOf(search);
    expect(offset, isNonNegative);
    expect(result.content.indexOf(search, offset + 1), isNegative);

    var testingData = driverFor(testFile).testingData!;
    var unitData = testingData.uriToFlowAnalysisData[result.uri]!;
    MapEntry<
      AstNode,
      FlowAnalysisPrePassForTesting<AstNode, PromotableElementImpl>
    >?
    root;
    for (var entry in unitData.flowAnalysisPrePass.entries) {
      var node = entry.key;
      // Annotations resolved outside of a declaration's root are roots of
      // their own.
      if (node is Annotation) continue;
      if (node.offset <= offset && offset < node.end) {
        if (root == null || node.length < root.key.length) {
          root = entry;
        }
      }
    }
    expect(root, isNotNull);

    var prePass = root!.value;
    var read = {
      for (var key in prePass.readAnywhere) prePass.variableForKey(key).name,
    };
    expect(read, isRead ? {'e'} : isEmpty);
  }
}
