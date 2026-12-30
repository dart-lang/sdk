// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:analyzer_testing/src/analysis_rule/pub_package_resolution.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(InvalidRuntimeCheckWithJSInteropTypesTest);
  });
}

@reflectiveTest
class InvalidRuntimeCheckWithJSInteropTypesTest extends LintRuleTest {
  @override
  String get lintRule => LintNames.invalid_runtime_check_with_js_interop_types;

  @override
  void setUp() {
    newPackage('js').addFile('lib/js.dart', r'''
library js;

// ignore: EXPORT_INTERNAL_LIBRARY
export 'dart:_js_annotations' show JS, staticInterop;
''');
    super.setUp();
  }

  test_baseTypesAs_dart_type_as_js_type() async {
    await _testCasts([_AsCast('int', 'JSNumber')]);
  }

  test_baseTypesAs_js_type_as_dart_type() async {
    await _testCasts([_AsCast('JSString', 'String')]);
  }

  test_baseTypesAs_js_type_as_same_js_type() async {
    await _testCasts([
      _AsCast('JSBoolean', 'JSBoolean', lint: false, unnecessary: true),
    ]);
  }

  test_baseTypesAs_js_type_as_subtype() async {
    await _testCasts([_AsCast('JSAny', 'JSObject', lint: false)]);
  }

  test_baseTypesAs_js_type_as_supertype() async {
    await _testCasts([_AsCast('JSArray', 'JSObject', lint: false)]);
  }

  test_baseTypesAs_js_type_as_top_type() async {
    await _testCasts([
      _AsCast('JSAny', 'Object', lint: false),
      _AsCast('JSObject', 'dynamic', lint: false),
      _AsCast('List<JSAny>', 'Object', lint: false),
      _AsCast('List<JSObject>', 'dynamic', lint: false),
    ]);
  }

  test_baseTypesAs_js_type_as_unrelated_js_type() async {
    await _testCasts([_AsCast('JSBoolean', 'JSUint8List')]);
  }

  test_baseTypesAs_top_type_as_js_type() async {
    await _testCasts(
      [
        _AsCast('Object', 'JSAny', lint: false),
        _AsCast('dynamic', 'JSObject', lint: false),
        _AsCast('List<JSAny>', 'Object', lint: false),
        _AsCast('List<JSObject>', 'dynamic', lint: false),
        // Like `Object as JSAny`, these are downcasts.
        _AsCast('Object', 'List<JSAny>', lint: false),
        _AsCast('dynamic', 'List<JSObject>', lint: false),
        _AsCast('T', 'List<JSAny>', lint: false),
        _AsCast('Object', '(JSAny,)', lint: false),
      ],
      typeParameters: ['T'],
    );
  }

  test_baseTypesIs_dart_type_is_js_type() async {
    await _testChecks([_IsCheck('int', 'JSNumber')]);
  }

  test_baseTypesIs_js_type_is_dart_type() async {
    await _testChecks([_IsCheck('JSString', 'String')]);
  }

  test_baseTypesIs_js_type_is_same_js_type() async {
    await _testChecks([
      _IsCheck('JSBoolean', 'JSBoolean', lint: false, unnecessary: true),
    ]);
  }

  test_baseTypesIs_js_type_is_subtype() async {
    await _testChecks([_IsCheck('JSAny', 'JSObject')]);
  }

  test_baseTypesIs_js_type_is_supertype() async {
    await _testChecks([
      _IsCheck('JSArray', 'JSObject', lint: false, unnecessary: true),
    ]);
  }

  test_baseTypesIs_js_type_is_top_type() async {
    await _testChecks([
      _IsCheck('JSAny', 'Object', lint: false, unnecessary: true),
      _IsCheck('JSObject', 'dynamic', lint: false, unnecessary: true),
      _IsCheck('List<JSAny>', 'Object', lint: false, unnecessary: true),
      _IsCheck('List<JSObject>', 'dynamic', lint: false, unnecessary: true),
    ]);
  }

  test_baseTypesIs_js_type_is_unrelated_js_type() async {
    await _testChecks([_IsCheck('JSBoolean', 'JSUint8List')]);
  }

  test_baseTypesIs_top_type_is_js_type() async {
    await _testChecks(
      [
        _IsCheck('Object', 'JSAny'),
        _IsCheck('dynamic', 'JSObject'),
        // The value may have any type arguments, e.g. `List<String>`.
        _IsCheck('Object', 'List<JSAny>'),
        _IsCheck('dynamic', 'List<JSObject>'),
        _IsCheck('T', 'List<JSAny>'),
        _IsCheck('Object', '(JSAny,)'),
      ],
      typeParameters: ['T'],
    );
  }

  test_catchClause_js_type() async {
    await assertDiagnosticsFromMarkup(r'''
        import 'dart:js_interop';

        void test() {
          try {
          } on [!JSString!] catch (_) {
          }
        }
      ''');
  }

  // Extension types are erased to their representation types, so this is
  // equivalent to catching a `List<JSString>`.
  test_catchClause_js_type_in_extension_type_representation() async {
    await assertDiagnosticsFromMarkup(r'''
        import 'dart:js_interop';

        extension type E(List<JSString> _) implements Object {}
        extension type F(List<String> _) implements Object {}

        void test() {
          try {
          } on [!E!] catch (_) {
          } on F catch (_) {
          }
        }
      ''');
  }

  // Make sure we don't check supertypes in catch clause.
  test_catchClause_js_type_in_supertype() async {
    await assertNoDiagnostics(r'''
        import 'dart:js_interop';

        class R<T> {}
        class D extends R<JSString> {}

        void test() {
          try {
          } on D catch (_) {
          }
        }
      ''');
  }

  test_catchClause_js_type_nested() async {
    await assertDiagnosticsFromMarkup(r'''
        import 'dart:js_interop';

        void test<T extends JSNumber>() {
          try {
          } on /*[0*/List<JSString>/*0]*/ catch (_) {
          } on /*[1*/T/*1]*/ catch (_) {
          } on /*[2*/List<T>/*2]*/ catch (_) {
          } on /*[3*/(List<T>,)/*3]*/ catch (_) {
          }
        }
      ''');
  }

  test_catchClause_static_interop_type() async {
    await assertDiagnosticsFromMarkup(r'''
        import 'dart:js_interop';

        @JS()
        @staticInterop
        class Foo {}

        void test() {
          try {
          } on [!Foo!] catch (_) {
          }
        }
      ''');
  }

  test_catchClause_static_interop_type_nested() async {
    await assertDiagnosticsFromMarkup(r'''
        import 'dart:js_interop';

        @JS()
        @staticInterop
        class Foo {}

        void test<T extends Foo>() {
          try {
          } on /*[0*/T Function()/*0]*/ catch (_) {
          } on /*[1*/Foo Function()/*1]*/ catch (_) {
          } on /*[2*/T/*2]*/ catch (_) {
          } on /*[3*/(T Function(),)/*3]*/ catch (_) {
          }
        }
      ''');
  }

  test_catchClause_user_interop_type() async {
    await assertDiagnosticsFromMarkup(r'''
        import 'dart:js_interop';

        extension type JSError(JSObject _) implements JSObject {}

        void test() {
          try {
          } on [!JSError!] catch (_) {
          }
        }
      ''');
  }

  test_catchClause_user_interop_type_nested() async {
    await assertDiagnosticsFromMarkup(r'''
        import 'dart:js_interop';

        extension type JSError(JSObject _) implements JSObject {}

        void test<T extends JSError>() {
          try {
          } on /*[0*/Map<String, T>/*0]*/ catch (_) {
          } on /*[1*/Map<String, JSError>/*1]*/ catch (_) {
          } on /*[2*/T/*2]*/ catch (_) {
          } on /*[3*/(Map<String, T>,)/*3]*/ catch (_) {
          }
        }
      ''');
  }

  test_collectionCast_iterable() async {
    await assertDiagnosticsFromMarkup(r'''
      import 'dart:collection';
      import 'dart:js';
      import 'dart:js_interop';

      typedef StringList = List<String>;

      abstract class CustomIterable<E> extends Iterable<E> {
        @override
        Iterable<R> cast<R>() => throw 0;
      }

      abstract class CustomJsStringList extends CustomIterable<JSString> {
        void testSuperAndImplicitThis() {
          /*[0*/super.cast<String>()/*0]*/;
          /*[1*/cast<String>()/*1]*/;
          /*[2*/whereType<String>()/*2]*/;
        }
      }

      extension on List<JSString> {
        void testImplicitThis() {
          /*[3*/cast<String>()/*3]*/;
          /*[4*/whereType<String>()/*4]*/;
        }
      }

      extension on Iterable<JSString> {
        void testPromotedThis() {
          if (this is List<JSString>) {
            /*[5*/cast<String>()/*5]*/;
            /*[6*/whereType<String>()/*6]*/;
          }
        }
      }

      void test(
        List<JSString> jsStrings,
        List<JSAny> jsAnys,
        List<JSObject> jsObjects,
        List<String> dartStrings,
        List<Object> objects,
        Set<JSString> jsStringSet,
        Queue<JSString> jsStringQueue,
        List<List<JSString>> nestedJsStrings,
        dynamic dynamicVar,
      ) {
        /*[7*/List<String>.from(jsStrings)/*7]*/;
        /*[8*/List<String>.from(growable: false, jsStrings)/*8]*/;
        /*[9*/StringList.from(jsStrings)/*9]*/;
        /*[10*/List<JSString>.from(dartStrings)/*10]*/;
        /*[11*/List<JSBoolean>.from(jsStrings)/*11]*/;
        /*[12*/List<JsObject>.from(jsObjects)/*12]*/;
        /*[13*/List<String>.unmodifiable(jsStrings)/*13]*/;
        /*[14*/Set<String>.from(jsStrings)/*14]*/;
        /*[15*/LinkedHashSet<String>.from(jsStrings)/*15]*/;
        /*[16*/Queue<String>.from(jsStrings)/*16]*/;
        /*[17*/jsStrings.cast<String>()/*17]*/;
        jsStrings/*[18*/..cast<String>()/*18]*/;
        /*[19*/dartStrings.cast<JSString>()/*19]*/;
        /*[20*/jsStrings.cast<JSBoolean>()/*20]*/;
        /*[21*/Iterable.castFrom<JSString, String>(jsStrings)/*21]*/;
        /*[22*/List.castFrom<JSString, String>(jsStrings)/*22]*/;
        /*[23*/List.castFrom<JSString, String>(dynamicVar)/*23]*/;
        /*[24*/Set.castFrom<JSString, String>(jsStringSet)/*24]*/;
        /*[25*/Set.castFrom<JSString, String>(
          newSet: <R>() => <R>{},
          jsStringSet,
        )/*25]*/;
        /*[26*/Queue.castFrom<JSString, String>(jsStringQueue)/*26]*/;
        /*[27*/List<List<String>>.from(nestedJsStrings)/*27]*/;
        List<String> _ = /*[28*/.from(jsStrings)/*28]*/;
        List<String> _ = /*[29*/.unmodifiable(jsStrings)/*29]*/;
        List<String> _ = /*[30*/.castFrom(jsStrings)/*30]*/;

        List<JSAny>.from(jsStrings);
        List<JSString>.from(jsAnys);
        List<Object>.from(jsStrings);
        List<JSString>.from(objects);
        List<dynamic>.from(jsStrings);
        List.from(jsStrings);
        jsStrings.cast<JSAny>();
        jsAnys.cast<JSString>();
        List.castFrom<JSString, JSAny>(jsStrings);
        List<String>.of(dartStrings);
        Set<String>.unmodifiable(dartStrings);
      }
    ''');
  }

  test_collectionCast_map() async {
    await assertDiagnosticsFromMarkup(r'''
      import 'dart:collection';
      import 'dart:js_interop';

      void test(
        Map<JSString, int> jsKeyMap,
        Map<String, JSNumber> jsValueMap,
        Map<JSString, JSNumber> jsBothMap,
        Map<String, JSAny> jsAnyValueMap,
      ) {
        /*[0*/Map<String, int>.from(jsKeyMap)/*0]*/;
        /*[1*/Map<String, int>.from(jsValueMap)/*1]*/;
        /*[2*//*[3*/Map<String, int>.from(jsBothMap)/*2]*//*3]*/;
        /*[4*/Map<String, int>.unmodifiable(jsValueMap)/*4]*/;
        /*[5*/LinkedHashMap<String, int>.from(jsValueMap)/*5]*/;
        /*[6*/HashMap<String, int>.from(jsValueMap)/*6]*/;
        /*[7*/jsKeyMap.cast<String, int>()/*7]*/;
        /*[8*/jsValueMap.cast<String, int>()/*8]*/;
        /*[9*//*[10*/jsBothMap.cast<String, int>()/*9]*//*10]*/;
        /*[11*/Map.castFrom<String, JSNumber, String, int>(jsValueMap)/*11]*/;
        Map<String, int> _ = /*[12*/.from(jsValueMap)/*12]*/;
        Map<String, int> _ = /*[13*/.unmodifiable(jsValueMap)/*13]*/;
        Map<String, int> _ = /*[14*/.castFrom(jsValueMap)/*14]*/;

        Map<JSAny, int>.from(jsKeyMap);
        Map<String, JSNumber>.from(jsAnyValueMap);
        jsKeyMap.cast<JSAny, int>();
        Map.castFrom<JSString, int, JSAny, int>(jsKeyMap);
      }
    ''');
  }

  test_collectionCast_stream() async {
    await assertDiagnosticsFromMarkup(r'''
      import 'dart:async';
      import 'dart:js_interop';

      void test(
        Stream<JSString> jsStream,
        Stream<JSAny> jsAnyStream,
        Stream<String> dartStream,
      ) {
        /*[0*/jsStream.cast<String>()/*0]*/;
        /*[1*/dartStream.cast<JSString>()/*1]*/;
        /*[2*/jsStream.cast<JSBoolean>()/*2]*/;
        /*[3*/Stream.castFrom<JSString, String>(jsStream)/*3]*/;
        Stream<String> _ = /*[4*/.castFrom(jsStream)/*4]*/;

        jsStream.cast<JSAny>();
        jsAnyStream.cast<JSString>();
        Stream.castFrom<JSString, JSAny>(jsStream);
      }
    ''');
  }

  test_collectionWhereType() async {
    await assertDiagnosticsFromMarkup(r'''
      import 'dart:js';
      import 'dart:js_interop';

      extension type Window(JSObject _) implements JSObject {}
      extension type SubWindow(Window _) implements Window {}

      void test(
        List<JSString> jsStrings,
        List<JSAny> jsAnys,
        List<JSObject> jsObjects,
        List<Window> windows,
        List<SubWindow> subWindows,
        List<String> dartStrings,
        List<Object> objects,
        List<dynamic> dynamics,
      ) {
        /*[0*/jsStrings.whereType<String>()/*0]*/;
        /*[1*/dartStrings.whereType<JSString>()/*1]*/;
        /*[2*/objects.whereType<JSAny>()/*2]*/;
        /*[3*/dynamics.whereType<JSObject>()/*3]*/;
        /*[4*/jsAnys.whereType<JSString>()/*4]*/;
        /*[5*/jsStrings.whereType<JSBoolean>()/*5]*/;
        /*[6*/jsObjects.whereType<Window>()/*6]*/;
        /*[7*/jsObjects.whereType<JsObject>()/*7]*/;
        jsStrings/*[8*/..whereType<String>()/*8]*/;

        jsStrings.whereType<JSAny>();
        jsStrings.whereType<Object>();
        jsStrings.whereType<dynamic>();
        windows.whereType<JSObject>();
        subWindows.whereType<Window>();
      }
    ''');
  }

  test_cyclicGenericInterfaceType_as() async {
    await _testCasts(
      [_AsCast('Object', 'A<T>', lint: false)],
      typeDeclarations: [
        r'''
      class A<T extends A<T>> {}
      ''',
      ],
      typeParameters: ['T extends A<T>'],
    );
  }

  test_cyclicGenericInterfaceType_is() async {
    await _testChecks(
      [_IsCheck('Object', 'A<T>', lint: false)],
      typeDeclarations: [
        r'''
      class A<T extends A<T>> {}
      ''',
      ],
      typeParameters: ['T extends A<T>'],
    );
  }

  test_dartJsTypesAs() async {
    await _testCasts(
      [
        _AsCast('JsObject', 'JSObject', dartJs: true),
        _AsCast('JSObject', 'JsObject', dartJs: true),
        _AsCast('A', 'JsObject', dartJs: true),
        _AsCast('JsObject', 'B', dartJs: true),
        _AsCast('List<JSAny>', 'List<JsObject>', dartJs: true),
        _AsCast('T', 'JSAny', dartJs: true),
        _AsCast('C', 'JSObject', dartJs: true),
        _AsCast('Object', 'JsObject', lint: false),
      ],
      typeParameters: ['T extends JsObject'],
      typeDeclarations: [
        r'''
      extension type A(JSObject _) {}
      ''',
        r'''
      @JS()
      @staticInterop
      class B {}
      ''',
        r'''
      extension type C(JsObject _) {}
      ''',
      ],
    );
  }

  test_dartJsTypesIs() async {
    await _testChecks(
      [
        _IsCheck('JsObject', 'JSObject', dartJs: true),
        _IsCheck('JSObject', 'JsObject', dartJs: true),
        _IsCheck('A', 'JsObject', dartJs: true),
        _IsCheck('JsObject', 'B', dartJs: true),
        _IsCheck('List<JSAny>', 'List<JsObject>', dartJs: true),
        _IsCheck('T', 'JSAny', dartJs: true),
        _IsCheck('C', 'JSObject', dartJs: true),
        _IsCheck('Object', 'JsObject', lint: false),
      ],
      typeParameters: ['T extends JsObject'],
      typeDeclarations: [
        r'''
      extension type A(JSObject _) {}
      ''',
        r'''
      @JS()
      @staticInterop
      class B {}
      ''',
        r'''
      extension type C(JsObject _) {}
      ''',
      ],
    );
  }

  // TODO(srujzs): Some of the following type tests should result in an error,
  // but this lint doesn't nest for function types.
  test_functionTypesAs_function_type_with_js_types_as() async {
    await _testCasts([
      _AsCast(
        'JSAny Function()',
        'JSAny Function()',
        lint: false,
        unnecessary: true,
      ),
      _AsCast('JSAny Function()', 'JSBoolean Function()', lint: false),
      _AsCast('JSBoolean Function()', 'JSAny Function()', lint: false),
      _AsCast('JSString Function()', 'JSBoolean Function()', lint: false),
      _AsCast(
        'void Function(JSAny)',
        'void Function(JSAny)',
        lint: false,
        unnecessary: true,
      ),
      _AsCast('void Function(JSAny)', 'void Function(JSBoolean)', lint: false),
      _AsCast('void Function(JSBoolean)', 'void Function(JSAny)', lint: false),
      _AsCast(
        'void Function(JSString)',
        'void Function(JSBoolean)',
        lint: false,
      ),
    ]);
  }

  // TODO(srujzs): Some of the following type tests should result in an error,
  // but this lint doesn't nest for function types.
  test_functionTypesIs_function_type_with_js_types_is() async {
    await _testChecks([
      _IsCheck(
        'JSAny Function()',
        'JSAny Function()',
        lint: false,
        unnecessary: true,
      ),
      _IsCheck('JSAny Function()', 'JSBoolean Function()', lint: false),
      _IsCheck(
        'JSBoolean Function()',
        'JSAny Function()',
        lint: false,
        unnecessary: true,
      ),
      _IsCheck('JSString Function()', 'JSBoolean Function()', lint: false),
      _IsCheck(
        'void Function(JSAny)',
        'void Function(JSAny)',
        lint: false,
        unnecessary: true,
      ),
      _IsCheck(
        'void Function(JSAny)',
        'void Function(JSBoolean)',
        lint: false,
        unnecessary: true,
      ),
      _IsCheck('void Function(JSBoolean)', 'void Function(JSAny)', lint: false),
      _IsCheck(
        'void Function(JSString)',
        'void Function(JSBoolean)',
        lint: false,
      ),
    ]);
  }

  test_genericTypesAs_dart_type_generic_as_js_type_generic() async {
    await _testCasts([
      _AsCast('List<int>', 'List<JSNumber>'),
      // `Future<JSNumber>` is unrelated to `int`, so it doesn't make the type
      // test valid.
      _AsCast('int', 'FutureOr<JSNumber>'),
    ]);
  }

  // For the purpose of this lint, generics on JS interop types are ignored.
  test_genericTypesAs_generic_js_type_as_generic_js_type() async {
    await _testCasts(
      [
        _AsCast('JSArray<JSString>', 'JSArray<JSAny>', lint: false),
        _AsCast('JSArray<JSAny>', 'JSArray<JSString>', lint: false),
        _AsCast('JSArray<JSString>', 'JSArray<JSBoolean>', lint: false),
        _AsCast('JSExportedDartFunction', 'JSFunction', lint: false),
        _AsCast(
          'JSExportedDartFunction<void Function()>',
          'JSFunction<int Function()>',
          lint: false,
        ),
        _AsCast(
          'JSExportedDartFunction',
          'JSExportedDartFunction',
          lint: false,
          unnecessary: true,
        ),
        _AsCast(
          'JSExportedDartFunction<void Function()>',
          'JSExportedDartFunction<int Function()>',
          lint: false,
        ),
        // User interop type generics are ignored currently.
        _AsCast('G<JSString>', 'G<int>', lint: false),
      ],
      typeDeclarations: ['extension type G<T>(JSObject _) {}'],
    );
  }

  test_genericTypesAs_generic_type_with_multiple_type_parameter_as() async {
    await _testCasts([
      _AsCast(
        'Map<JSBoolean, JSBoolean>',
        'Map<JSBoolean, JSBoolean>',
        lint: false,
        unnecessary: true,
      ),
      _AsCast('Map<JSObject, JSString>', 'Map<JSAny, JSAny>', lint: false),
      _AsCast('Map<JSObject, JSString>', 'Map<JSAny, JSBoolean>'),
      _AsCast('Map<JSAny, JSString>', 'Map<JSObject, JSString>', lint: false),
      _AsCast('Map<JSAny, JSString>', 'Map<JSObject, JSBoolean>'),
    ]);
  }

  test_genericTypesAs_js_type_generic_as_dart_type_generic() async {
    await _testCasts([
      _AsCast('List<JSString>', 'List<String>'),
      _AsCast('FutureOr<JSString>', 'String'),
    ]);
  }

  test_genericTypesAs_js_type_generic_as_same_js_type_generic() async {
    await _testCasts([
      _AsCast('Set<JSString>', 'Set<JSString>', lint: false, unnecessary: true),
      _AsCast(
        'FutureOr<JSString>',
        'FutureOr<JSString>',
        lint: false,
        unnecessary: true,
      ),
    ]);
  }

  test_genericTypesAs_js_type_generic_as_subtype_generic() async {
    await _testCasts(
      [
        _AsCast('List<JSAny>', 'List<JSObject>', lint: false),
        _AsCast('FutureOr<JSAny>', 'FutureOr<JSObject>', lint: false),
        _AsCast('JSAny', 'FutureOr<JSObject>', lint: false),
        _AsCast('JSAny', 'FutureOr<FutureOr<JSObject>>', lint: false),
        _AsCast(
          'List<FutureOr<JSAny>>',
          'List<FutureOr<JSObject>>',
          lint: false,
        ),
        // The value may be a `Future`, which is a Dart value that is cast to a
        // JS interop type. Users can avoid this by first checking that the
        // value `is! Future`, which promotes it to the JS interop type.
        _AsCast('FutureOr<JSAny>', 'JSAny'),
        // `T` may be instantiated with an incompatible `Future`, e.g.
        // `Future<JSString>`, which is then cast to `Future<JSObject>`.
        _AsCast('T', 'FutureOr<JSObject>'),
        // F-bounded type parameters shouldn't loop indefinitely.
        _AsCast('(F, JSString)', '(FutureOr<G>, JSAny)', lint: false),
      ],
      typeParameters: [
        'T extends Future<JSAny>',
        'F extends Future<F>',
        'G extends Future<G>',
      ],
    );
  }

  test_genericTypesAs_js_type_generic_as_supertype_generic() async {
    await _testCasts([
      _AsCast('Future<JSArray>', 'Future<JSObject>', lint: false),
      // The value only needs to match one alternative of the `FutureOr`.
      _AsCast('Future<JSObject>', 'FutureOr<Future<JSAny>>', lint: false),
      _AsCast(
        'Future<Future<JSObject>>',
        'FutureOr<Future<JSAny>>',
        lint: false,
      ),
      _AsCast(
        'Future<Future<Future<JSString>>>',
        'FutureOr<Future<Future<JSAny>>>',
        lint: false,
      ),
      _AsCast(
        'Future<FutureOr<JSString>>',
        'FutureOr<Future<FutureOr<JSAny>>>',
        lint: false,
      ),
      // The value may be a `Future<FutureOr<JSString>>`, which is compared
      // with `Future<JSAny>`.
      _AsCast('FutureOr<FutureOr<JSString>>', 'FutureOr<JSAny>'),
    ]);
  }

  test_genericTypesAs_js_type_generic_as_top_type_generic() async {
    await _testCasts([
      _AsCast('List<JSAny>', 'List<Object>', lint: false),
      _AsCast('List<JSAny>', 'List<dynamic>', lint: false),
      _AsCast('FutureOr<JSObject>', 'Object', lint: false),
    ]);
  }

  test_genericTypesAs_js_type_generic_as_unrelated_js_type_generic() async {
    await _testCasts([_AsCast('List<JSBoolean>', 'List<JSUint8List>')]);
  }

  test_genericTypesAs_js_type_generic_as_unrelated_js_type_generic_with_unrelated_container() async {
    await _testCasts([
      _AsCast('List<JSBoolean>', 'Set<JSUint8List>', lint: false),
    ]);
  }

  test_genericTypesAs_js_type_generic_with_container_inheritance_as() async {
    await _testCasts([
      _AsCast('List<JSBoolean>', 'Iterable<JSBoolean>', lint: false),
      _AsCast('Iterable<JSObject>', 'List<JSObject>', lint: false),
      _AsCast('List<JSBoolean>', 'Iterable<JSAny>', lint: false),
      _AsCast('Iterable<JSArray>', 'List<JSObject>', lint: false),
      _AsCast('List<JSAny>', 'Iterable<JSBoolean>', lint: false),
      _AsCast('Iterable<JSObject>', 'List<JSArray>', lint: false),
      _AsCast('List<JSString>', 'Iterable<JSBoolean>'),
      _AsCast('Iterable<JSBoolean>', 'List<JSString>'),
    ]);
  }

  test_genericTypesAs_js_type_generic_with_declared_supertype_as() async {
    await _testCasts(
      [
        _AsCast('A', 'R<JSString>'),
        _AsCast('B', 'R<JSString>'),
        _AsCast('C<String>', 'R<JSString>'),
        _AsCast('R<JSString>', 'D', lint: false),
        _AsCast('R<JSBoolean>', 'D'),
        _AsCast('D', 'R<String>'),
        _AsCast('R<String>', 'D'),
        // Type arguments that the left type doesn't determine may be anything
        // within their bounds.
        _AsCast('I', 'F<JSString>', lint: false),
        _AsCast('R<String>', 'G<String, JSString>', lint: false),
        _AsCast('I', 'S<JSString>', lint: false),
      ],
      typeDeclarations: [
        'class R<T> {}',
        'class A extends R<String> {}',
        'final class B extends R<String> {}',
        'final class C<T> extends R<T> {}',
        'class D extends R<JSString> {}',
        'class I {}',
        'class F<T> implements I {}',
        'class G<T, U> extends R<T> {}',
        'class S<T extends JSString> implements I {}',
      ],
    );
  }

  test_genericTypesAs_js_type_in_extension_type_representation_as() async {
    await _testCasts(
      [
        // `E` erases to `List<JSString>`.
        _AsCast('E', 'List<String>'),
        _AsCast('List<String>', 'E'),
        _AsCast('E', 'List<JSString>', lint: false),
        _AsCast('F', 'List<String>', lint: false),
      ],
      typeDeclarations: [
        'extension type E(List<JSString> _) {}',
        'extension type F(List<String> _) {}',
      ],
    );
  }

  test_genericTypesAs_js_type_in_supertypes_as() async {
    await _testCasts(
      [
        // `D` is only a `S<JSString>`, so `R<String>` doesn't involve interop
        // types.
        _AsCast('R<String>', 'D', lint: false),
        _AsCast('D', 'R<String>', lint: false),
        _AsCast('S<String>', 'D'),
        _AsCast('D', 'S<String>'),
        // The interop type is in a supertype of a type argument of a
        // supertype.
        _AsCast('R<S<String>>', 'F'),
        _AsCast('R<S<JSString>>', 'F', lint: false),
        // Cyclic supertypes.
        _AsCast('Comparable<String>', 'C', lint: false),
        _AsCast('R<String>', 'E', lint: false),
        _AsCast('R<JSString>', 'E'),
        // Supertypes that make nested type pairs repeat or grow indefinitely.
        _AsCast('R<H>', 'H', lint: false),
        _AsCast('R<I<int>>', 'I<int>', lint: false),
      ],
      typeDeclarations: [
        'class R<T> {}',
        'class S<T> {}',
        'class D extends R<String> implements S<JSString> {}',
        'class F extends R<G> {}',
        'class G extends S<JSString> {}',
        'abstract class C implements Comparable<C> {}',
        'class E extends R<E> {}',
        'class H extends R<R<H>> implements S<JSString> {}',
        'class I<T> extends R<R<I<R<T>>>> implements S<JSString> {}',
      ],
    );
  }

  test_genericTypesAs_top_type_generic_as_js_type_generic() async {
    await _testCasts([
      _AsCast('List<Object>', 'List<JSAny>', lint: false),
      _AsCast('List<dynamic>', 'List<JSArray>', lint: false),
      // The value may be either alternative of the `FutureOr`.
      _AsCast('Object', 'FutureOr<JSAny>', lint: false),
      _AsCast('Future<Object>', 'FutureOr<Future<JSAny>>', lint: false),
    ]);
  }

  test_genericTypesIs_dart_type_generic_is_js_type_generic() async {
    await _testChecks([
      _IsCheck('List<int>', 'List<JSNumber>'),
      // `Future<JSNumber>` is unrelated to `int`, so it doesn't make the type
      // test valid.
      _IsCheck('int', 'FutureOr<JSNumber>'),
    ]);
  }

  // For the purpose of this lint, generics on JS interop types are ignored.
  test_genericTypesIs_generic_js_type_is_generic_js_type() async {
    await _testChecks(
      [
        _IsCheck(
          'JSArray<JSString>',
          'JSArray<JSAny>',
          lint: false,
          unnecessary: true,
        ),
        _IsCheck('JSArray<JSAny>', 'JSArray<JSString>', lint: false),
        _IsCheck('JSArray<JSString>', 'JSArray<JSBoolean>', lint: false),
        _IsCheck(
          'JSExportedDartFunction',
          'JSFunction',
          lint: false,
          unnecessary: true,
        ),
        _IsCheck(
          'JSExportedDartFunction<void Function()>',
          'JSFunction<int Function()>',
          lint: false,
        ),
        _IsCheck(
          'JSExportedDartFunction',
          'JSExportedDartFunction',
          lint: false,
          unnecessary: true,
        ),
        _IsCheck(
          'JSExportedDartFunction<void Function()>',
          'JSExportedDartFunction<int Function()>',
          lint: false,
        ),
        _IsCheck('G<JSString>', 'G<int>', lint: false),
      ],
      typeDeclarations: ['extension type G<T>(JSObject _) {}'],
    );
  }

  test_genericTypesIs_generic_type_with_multiple_type_parameter_is() async {
    await _testChecks([
      _IsCheck(
        'Map<JSBoolean, JSBoolean>',
        'Map<JSBoolean, JSBoolean>',
        lint: false,
        unnecessary: true,
      ),
      _IsCheck(
        'Map<JSObject, JSString>',
        'Map<JSAny, JSAny>',
        lint: false,
        unnecessary: true,
      ),
      _IsCheck('Map<JSObject, JSString>', 'Map<JSAny, JSBoolean>'),
      _IsCheck('Map<JSAny, JSString>', 'Map<JSObject, JSString>'),
      _IsCheck('Map<JSAny, JSString>', 'Map<JSObject, JSBoolean>'),
    ]);
  }

  test_genericTypesIs_js_type_generic_is_dart_type_generic() async {
    await _testChecks([
      _IsCheck('List<JSString>', 'List<String>'),
      _IsCheck('FutureOr<JSString>', 'String'),
    ]);
  }

  test_genericTypesIs_js_type_generic_is_same_js_type_generic() async {
    await _testChecks([
      _IsCheck(
        'Set<JSString>',
        'Set<JSString>',
        lint: false,
        unnecessary: true,
      ),
      _IsCheck(
        'FutureOr<JSString>',
        'FutureOr<JSString>',
        lint: false,
        unnecessary: true,
      ),
    ]);
  }

  test_genericTypesIs_js_type_generic_is_subtype_generic() async {
    await _testChecks(
      [
        _IsCheck('List<JSAny>', 'List<JSObject>'),
        _IsCheck('FutureOr<JSAny>', 'FutureOr<JSObject>'),
        _IsCheck('JSAny', 'FutureOr<JSObject>'),
        _IsCheck('JSAny', 'FutureOr<FutureOr<JSObject>>'),
        _IsCheck('List<FutureOr<JSAny>>', 'List<FutureOr<JSObject>>'),
        _IsCheck('FutureOr<JSAny>', 'JSAny'),
        // `T` may be instantiated with a type that's not a subtype of
        // `Future<JSObject>`.
        _IsCheck('T', 'FutureOr<JSObject>'),
        // F-bounded type parameters shouldn't loop indefinitely.
        _IsCheck('(F, JSString)', '(FutureOr<G>, JSAny)', lint: false),
      ],
      typeParameters: [
        'T extends Future<JSAny>',
        'F extends Future<F>',
        'G extends Future<G>',
      ],
    );
  }

  test_genericTypesIs_js_type_generic_is_supertype_generic() async {
    await _testChecks([
      _IsCheck(
        'Future<JSArray>',
        'Future<JSObject>',
        lint: false,
        unnecessary: true,
      ),
      // The value only needs to match one alternative of the `FutureOr`.
      _IsCheck(
        'Future<JSObject>',
        'FutureOr<Future<JSAny>>',
        lint: false,
        unnecessary: true,
      ),
      _IsCheck(
        'Future<Future<JSObject>>',
        'FutureOr<Future<JSAny>>',
        lint: false,
        unnecessary: true,
      ),
      _IsCheck(
        'Future<Future<Future<JSString>>>',
        'FutureOr<Future<Future<JSAny>>>',
        lint: false,
        unnecessary: true,
      ),
      _IsCheck(
        'Future<FutureOr<JSString>>',
        'FutureOr<Future<FutureOr<JSAny>>>',
        lint: false,
        unnecessary: true,
      ),
      // The value may be a `Future<FutureOr<JSString>>`, which is compared
      // with `Future<JSAny>`.
      _IsCheck('FutureOr<FutureOr<JSString>>', 'FutureOr<JSAny>'),
    ]);
  }

  test_genericTypesIs_js_type_generic_is_top_type_generic() async {
    await _testChecks([
      _IsCheck('List<JSAny>', 'List<Object>', lint: false, unnecessary: true),
      _IsCheck('List<JSAny>', 'List<dynamic>', lint: false, unnecessary: true),
      _IsCheck('FutureOr<JSObject>', 'Object', lint: false, unnecessary: true),
    ]);
  }

  test_genericTypesIs_js_type_generic_is_unrelated_js_type_generic() async {
    await _testChecks([_IsCheck('List<JSBoolean>', 'List<JSUint8List>')]);
  }

  test_genericTypesIs_js_type_generic_is_unrelated_js_type_generic_with_unrelated_container() async {
    await _testChecks([
      _IsCheck('List<JSBoolean>', 'Set<JSUint8List>', lint: false),
    ]);
  }

  test_genericTypesIs_js_type_generic_with_container_inheritance_is() async {
    await _testChecks([
      _IsCheck(
        'List<JSBoolean>',
        'Iterable<JSBoolean>',
        lint: false,
        unnecessary: true,
      ),
      _IsCheck('Iterable<JSObject>', 'List<JSObject>', lint: false),
      _IsCheck(
        'List<JSBoolean>',
        'Iterable<JSAny>',
        lint: false,
        unnecessary: true,
      ),
      _IsCheck('Iterable<JSArray>', 'List<JSObject>', lint: false),
      _IsCheck('List<JSAny>', 'Iterable<JSBoolean>'),
      _IsCheck('Iterable<JSObject>', 'List<JSArray>'),
      _IsCheck('List<JSString>', 'Iterable<JSBoolean>'),
      _IsCheck('Iterable<JSBoolean>', 'List<JSString>'),
    ]);
  }

  test_genericTypesIs_js_type_generic_with_declared_supertype_is() async {
    await _testChecks(
      [
        _IsCheck('A', 'R<JSString>'),
        _IsCheck('B', 'R<JSString>'),
        _IsCheck('C<String>', 'R<JSString>'),
        _IsCheck('R<JSString>', 'D', lint: false),
        _IsCheck('R<JSBoolean>', 'D'),
        _IsCheck('D', 'R<String>'),
        _IsCheck('R<String>', 'D'),
        // Type arguments that the left type doesn't determine may be anything
        // within their bounds.
        _IsCheck('I', 'F<JSString>'),
        _IsCheck('R<String>', 'G<String, JSString>'),
        _IsCheck('I', 'S<JSString>', lint: false),
      ],
      typeDeclarations: [
        'class R<T> {}',
        'class A extends R<String> {}',
        'final class B extends R<String> {}',
        'final class C<T> extends R<T> {}',
        'class D extends R<JSString> {}',
        'class I {}',
        'class F<T> implements I {}',
        'class G<T, U> extends R<T> {}',
        'class S<T extends JSString> implements I {}',
      ],
    );
  }

  test_genericTypesIs_js_type_in_extension_type_representation_is() async {
    await _testChecks(
      [
        // `E` erases to `List<JSString>`.
        _IsCheck('E', 'List<String>'),
        _IsCheck('List<String>', 'E'),
        _IsCheck('E', 'List<JSString>', lint: false),
        _IsCheck('F', 'List<String>', lint: false),
      ],
      typeDeclarations: [
        'extension type E(List<JSString> _) {}',
        'extension type F(List<String> _) {}',
      ],
    );
  }

  test_genericTypesIs_js_type_in_supertypes_is() async {
    await _testChecks(
      [
        // `D` is only a `S<JSString>`, so `R<String>` doesn't involve interop
        // types.
        _IsCheck('R<String>', 'D', lint: false),
        _IsCheck('D', 'R<String>', lint: false, unnecessary: true),
        _IsCheck('S<String>', 'D'),
        _IsCheck('D', 'S<String>'),
        // The interop type is in a supertype of a type argument of a
        // supertype.
        _IsCheck('R<S<String>>', 'F'),
        _IsCheck('R<S<JSString>>', 'F', lint: false),
        // Cyclic supertypes.
        _IsCheck('Comparable<String>', 'C', lint: false),
        _IsCheck('R<String>', 'E', lint: false),
        _IsCheck('R<JSString>', 'E'),
        // Supertypes that make nested type pairs repeat or grow indefinitely.
        _IsCheck('R<H>', 'H', lint: false),
        _IsCheck('R<I<int>>', 'I<int>', lint: false),
      ],
      typeDeclarations: [
        'class R<T> {}',
        'class S<T> {}',
        'class D extends R<String> implements S<JSString> {}',
        'class F extends R<G> {}',
        'class G extends S<JSString> {}',
        'abstract class C implements Comparable<C> {}',
        'class E extends R<E> {}',
        'class H extends R<R<H>> implements S<JSString> {}',
        'class I<T> extends R<R<I<R<T>>>> implements S<JSString> {}',
      ],
    );
  }

  test_genericTypesIs_top_type_generic_is_js_type_generic() async {
    await _testChecks([
      _IsCheck('List<Object>', 'List<JSAny>'),
      _IsCheck('List<dynamic>', 'List<JSArray>'),
      // The value may be either alternative of the `FutureOr`.
      _IsCheck('Object', 'FutureOr<JSAny>'),
      _IsCheck('Future<Object>', 'FutureOr<Future<JSAny>>'),
    ]);
  }

  test_nullabilityAs_js_type_as_js_type() async {
    await _testCasts([
      _AsCast('JSAny?', 'JSAny', lint: false),
      _AsCast('JSAny', 'JSAny?', lint: false),
      _AsCast('JSAny?', 'JSAny?', lint: false, unnecessary: true),
      _AsCast('JSAny?', 'JSArray', lint: false),
      _AsCast('JSAny', 'JSArray?', lint: false),
      _AsCast('JSAny?', 'JSArray?', lint: false),
      _AsCast('JSArray', 'JSAny?', lint: false),
      _AsCast('JSArray?', 'JSAny', lint: false),
      _AsCast('JSArray?', 'JSAny?', lint: false),
      _AsCast('JSString?', 'JSArray'),
      _AsCast('JSString', 'JSArray?'),
      _AsCast('JSString?', 'JSArray?'),
    ]);
  }

  test_nullabilityAs_null_as_js_type() async {
    await assertDiagnostics(
      '''
    import 'dart:js_interop';

    void foo() {
      null as JSAny;
      null as JSArray?;
    }
    ''',
      [
        error(diag.castFromNullAlwaysFails, 54, 13),
        error(diag.deadCode, 75, 17),
      ],
    );
  }

  test_nullabilityAs_user_interop_type_as_user_interop_type() async {
    await _testCasts(
      [
        _AsCast('A', 'A?', lint: false),
        _AsCast('A?', 'A', lint: false),
        _AsCast('A?', 'A?', lint: false, unnecessary: true),
        _AsCast('A?', 'B', lint: false),
        _AsCast('A', 'B?', lint: false),
        _AsCast('A?', 'B?', lint: false),
        _AsCast('B?', 'A', lint: false),
        _AsCast('B', 'A?', lint: false),
        _AsCast('B?', 'A?', lint: false),
      ],
      typeDeclarations: [
        r'''
      extension type A(JSObject _) {}
      ''',
        r'''
      extension type B(JSObject _) implements A {}
      ''',
      ],
    );
  }

  test_nullabilityIs_js_type_is_js_type() async {
    await _testChecks([
      _IsCheck('JSAny?', 'JSAny', lint: false),
      _IsCheck('JSAny', 'JSAny?', lint: false, unnecessary: true),
      _IsCheck('JSAny?', 'JSAny?', lint: false, unnecessary: true),
      _IsCheck('JSAny?', 'JSArray'),
      _IsCheck('JSAny', 'JSArray?'),
      _IsCheck('JSAny?', 'JSArray?'),
      _IsCheck('JSArray', 'JSAny?', lint: false, unnecessary: true),
      _IsCheck('JSArray?', 'JSAny', lint: false),
      _IsCheck('JSArray?', 'JSAny?', lint: false, unnecessary: true),
      _IsCheck('JSString?', 'JSArray'),
      _IsCheck('JSString', 'JSArray?'),
      _IsCheck('JSString?', 'JSArray?'),
    ]);
  }

  test_nullabilityIs_null_is_js_type() async {
    await assertDiagnostics(
      '''
    import 'dart:js_interop';

    void foo() {
      null is JSAny;
      null is JSArray?;
    }
    ''',
      [error(diag.unnecessaryTypeCheckTrue, 75, 16)],
    );
  }

  test_nullabilityIs_user_interop_type_is_user_interop_type() async {
    await _testChecks(
      [
        _IsCheck('A', 'A?', lint: false, unnecessary: true),
        _IsCheck('A?', 'A', lint: false),
        _IsCheck('A?', 'A?', lint: false, unnecessary: true),
        _IsCheck('A?', 'B'),
        _IsCheck('A', 'B?'),
        _IsCheck('A?', 'B?'),
        _IsCheck('B?', 'A', lint: false),
        _IsCheck('B', 'A?', lint: false, unnecessary: true),
        _IsCheck('B?', 'A?', lint: false, unnecessary: true),
      ],
      typeDeclarations: [
        r'''
      extension type A(JSObject _) {}
      ''',
        r'''
      extension type B(JSObject _) implements A {}
      ''',
      ],
    );
  }

  test_patternsAs() async {
    await assertDiagnosticsFromMarkup(r'''
      import 'dart:js_interop';

      void test(List<String> strings, String string, JSAny jsAny, dynamic d) {
        if (strings case /*[0*/var _ as List<JSString>/*0]*/) {}
        var (/*[1*/_ as JSString/*1]*/,) = (string,);

        if (jsAny case var _ as JSString) {}
        var (JSString _,) = (d,);
      }
    ''');
  }

  test_patternsIs() async {
    await assertDiagnosticsFromMarkup(r'''
      import 'dart:js_interop';

      extension type Window(JSObject _) implements JSObject {}

      void test(
        Object o,
        JSAny jsAny,
        JSObject jsObject,
        List<Object> objects,
        dynamic d,
      ) {
        // Declared variable pattern.
        if (o case /*[0*/JSString s/*0]*/) print(s);
        // Wildcard pattern.
        if (o case /*[1*/JSString _/*1]*/) {}
        // Object pattern.
        if (o case /*[2*/JSArray()/*2]*/) {}
        // List pattern.
        if (o case /*[3*/<JSAny>[]/*3]*/) {}
        // Map pattern.
        if (o case /*[4*/<String, JSAny>{'k': _}/*4]*/) {}
        // Subpattern within a list pattern.
        if (objects case [/*[5*/JSString _/*5]*/]) {}
        // List pattern with an inferred type, `List<Object?>`.
        if (jsAny case /*[6*/[_]/*6]*/) {}
        // Object pattern with a user interop type.
        if (jsObject case /*[7*/Window()/*7]*/) {}
        // Matching contexts check values of type `dynamic`.
        switch (d) {
          case /*[8*/JSString _/*8]*/:
        }
        // Record pattern.
        if (jsAny case /*[9*/(_, _)/*9]*/) {}
        // Positional and named record fields.
        if ((1, jsAny) case (/*[10*/JSNumber _/*10]*/, /*[11*/JSString _/*11]*/)) {}
        if ((a: 1, b: jsAny)
            case (a: /*[12*/JSNumber _/*12]*/, b: /*[13*/JSString _/*13]*/)) {}

        if (jsObject case JSAny _) {}
      }
    ''');
  }

  test_staticInteropAs_js_type_as_static_interop_type() async {
    await _testCasts(
      [
        _AsCast('JSAny', 'A', lint: false),
        _AsCast('JSObject', 'A', lint: false),
        _AsCast('JSArray', 'A', lint: false),
        _AsCast('JSBoolean', 'A'),
      ],
      typeDeclarations: [
        r'''
      @JS()
      @staticInterop
      class A {}
      ''',
      ],
    );
  }

  test_staticInteropAs_static_interop_type_as_js_type() async {
    await _testCasts(
      [
        _AsCast('A', 'JSAny', lint: false),
        _AsCast('A', 'JSObject', lint: false),
        _AsCast('A', 'JSArray', lint: false),
        _AsCast('A', 'JSBoolean'),
      ],
      typeDeclarations: [
        r'''
      @JS()
      @staticInterop
      class A {}
      ''',
      ],
    );
  }

  test_staticInteropAs_static_interop_type_as_unrelated_type() async {
    await _testCasts(
      [_AsCast('A', 'String')],
      typeDeclarations: [
        r'''
      @JS()
      @staticInterop
      class A {}
      ''',
      ],
    );
  }

  test_staticInteropAs_unrelated_type_as_static_interop_type() async {
    await _testCasts(
      [_AsCast('String', 'A')],
      typeDeclarations: [
        r'''
      @JS()
      @staticInterop
      class A {}
      ''',
      ],
    );
  }

  // Since A is an unrelated type, we warn users so they don't think a runtime
  // check is done to ensure the value actually is an A.
  test_staticInteropIs_js_type_is_static_interop_type() async {
    await _testChecks(
      [
        _IsCheck('JSAny', 'A'),
        _IsCheck('JSObject', 'A'),
        _IsCheck('JSArray', 'A'),
        _IsCheck('JSBoolean', 'A'),
      ],
      typeDeclarations: [
        r'''
      @JS()
      @staticInterop
      class A {}
      ''',
      ],
    );
  }

  test_staticInteropIs_static_interop_type_is_js_type() async {
    await _testChecks(
      [
        _IsCheck('A', 'JSAny', lint: false),
        _IsCheck('A', 'JSObject', lint: false),
        _IsCheck('A', 'JSArray'),
        _IsCheck('A', 'JSBoolean'),
      ],
      typeDeclarations: [
        r'''
      @JS()
      @staticInterop
      class A {}
      ''',
      ],
    );
  }

  test_staticInteropIs_static_interop_type_is_unrelated_type() async {
    await _testChecks(
      [_IsCheck('A', 'String')],
      typeDeclarations: [
        r'''
      @JS()
      @staticInterop
      class A {}
      ''',
      ],
    );
  }

  test_staticInteropIs_unrelated_type_is_static_interop_type() async {
    await _testChecks(
      [_IsCheck('String', 'A')],
      typeDeclarations: [
        r'''
      @JS()
      @staticInterop
      class A {}
      ''',
      ],
    );
  }

  test_typeParametersAs_js_type_as_js_type_parameter() async {
    await _testCasts(
      [
        _AsCast('JSAny', 'T', lint: false),
        _AsCast('JSObject', 'T', lint: false),
        _AsCast('JSBoolean', 'T'),
        // This may or may not be a side cast, so warn.
        _AsCast('JSArray', 'T'),
      ],
      typeParameters: ['T extends JSObject'],
    );
  }

  test_typeParametersAs_js_type_parameter_as_js_type() async {
    await _testCasts(
      [
        _AsCast('T', 'JSAny', lint: false),
        _AsCast('T', 'JSObject', lint: false),
        _AsCast('T', 'JSBoolean'),
        // This may or may not be a side cast, so warn.
        _AsCast('T', 'JSUint8List'),
      ],
      typeParameters: ['T extends JSObject'],
    );
  }

  test_typeParametersAs_js_type_parameter_as_js_type_parameter() async {
    await _testCasts(
      [
        _AsCast('T', 'T', lint: false, unnecessary: true),
        _AsCast('U', 'U', lint: false, unnecessary: true),
        _AsCast('V', 'V', lint: false, unnecessary: true),
        _AsCast('T', 'U'),
        _AsCast('U', 'T'),
        _AsCast('T', 'V'),
        _AsCast('V', 'T'),
        _AsCast('U', 'V'),
        _AsCast('V', 'U'),
      ],
      typeParameters: [
        'T extends JSAny',
        'U extends JSArray',
        'V extends JSBoolean',
      ],
    );
  }

  test_typeParametersAs_nested_js_type_bound_as() async {
    await _testCasts(
      [
        // Type parameters may be instantiated with any subtype of their bound,
        // e.g. `T` and `U` with `List<JSUint8List>`, so like `T as JSArray`
        // where `T extends JSObject`, these may be side casts between JS
        // interop types.
        _AsCast('T', 'List<JSObject>'),
        _AsCast('U', 'List<JSArray>'),
        _AsCast('List<JSArray>', 'U'),
        _AsCast('T', 'U'),
        _AsCast('U', 'T'),
        // Upcasts from and downcasts to a type parameter are valid for every
        // instantiation.
        _AsCast('U', 'List<JSAny>', lint: false),
        _AsCast('List<JSObject>', 'U', lint: false),
        _AsCast('List<JSAny>', 'U', lint: false),
        _AsCast('V', 'U', lint: false),
        _AsCast('List<U>', 'List<U>', lint: false, unnecessary: true),
        // Casts between JS interop types and Dart types.
        _AsCast('T', 'List<String>'),
        _AsCast('List<String>', 'U'),
        // `FutureOr` bounds are compared through their alternatives.
        _AsCast('JSAny', 'W', lint: false),
        _AsCast('X', 'JSObject'),
        // `Y` is expanded using `W`'s expansion, so their relationship is kept
        // and this is a downcast.
        _AsCast('W', 'FutureOr<Y>', lint: false),
        // The `Z` alternative is a downcast, which makes the cast valid even
        // though the `Future<Z>` alternative isn't.
        _AsCast('Future<JSString>', 'FutureOr<Z>', lint: false),
        // Bounds are expanded as deeply as needed, including records and user
        // JS interop types.
        _AsCast('L', 'List<List<JSObject>>'),
        _AsCast('R', '(JSObject,)'),
        _AsCast('M', 'List<B>', lint: false),
        // Bounds that don't align have no nested type tests.
        _AsCast('T', 'S', lint: false),
      ],
      typeParameters: [
        'T extends List<JSAny>',
        'U extends List<JSObject>',
        'V extends U',
        'W extends FutureOr<JSObject>',
        'X extends FutureOr<JSAny>',
        'Y extends W',
        'Z extends Future<JSString>',
        'L extends List<List<JSAny>>',
        'M extends List<A>',
        'R extends (JSAny,)',
        'S extends Set<JSObject>',
      ],
      typeDeclarations: [
        'extension type A(JSObject _) {}',
        'extension type B(JSObject _) {}',
      ],
    );
  }

  test_typeParametersAs_nested_user_interop_type_parameter_as_user_interop_type() async {
    await _testCasts(
      [
        _AsCast('T', 'A?', lint: false),
        _AsCast('U?', 'A', lint: false),
        _AsCast('V', 'A?', lint: false),
        _AsCast('W?', 'A', lint: false),
        _AsCast('X', 'A', lint: false),
        _AsCast('Y?', 'A', lint: false),
      ],
      typeParameters: [
        'T extends A',
        'U extends B?',
        'V extends T',
        'W extends U',
        'X extends T?',
        'Y extends U?',
      ],
      typeDeclarations: [
        r'''
      extension type A(JSObject _) {}
      ''',
        r'''
      extension type B(JSObject _) {}
      ''',
      ],
    );
  }

  test_typeParametersAs_unrelated_type_as_js_type_parameter() async {
    await _testCasts(
      [_AsCast('String', 'T')],
      typeParameters: ['T extends JSAny'],
    );
  }

  test_typeParametersAs_unrelated_type_parameter_as_js_type() async {
    await _testCasts(
      [_AsCast('T', 'JSAny'), _AsCast('U', 'JSNumber')],
      typeParameters: ['T', 'U extends int'],
    );
  }

  test_typeParametersAs_user_interop_type_parameter_as() async {
    await _testCasts(
      [
        _AsCast('T', 'JSAny', lint: false),
        _AsCast('U', 'JSObject', lint: false),
        _AsCast('T', 'JSUint8List'),
        _AsCast('U', 'JSArray'),
        _AsCast('JSAny', 'T', lint: false),
        _AsCast('JSObject', 'U', lint: false),
        _AsCast('JSUint8List', 'T'),
        _AsCast('JSArray', 'U'),
        _AsCast('T', 'A', lint: false),
        _AsCast('T', 'B', lint: false),
        _AsCast('U', 'A'),
        _AsCast('U', 'B', lint: false),
        _AsCast('A', 'T', lint: false),
        _AsCast('A', 'U'),
        _AsCast('B', 'T', lint: false),
        _AsCast('B', 'U', lint: false),
        _AsCast('T', 'U'),
        _AsCast('U', 'T'),
      ],
      typeParameters: ['T extends A', 'U extends B'],
      typeDeclarations: [
        r'''
      extension type A(JSTypedArray _) {}
      ''',
        r'''
      @JS()
      @staticInterop
      class B {}
      ''',
      ],
    );
  }

  test_typeParametersIs_js_type_is_js_type_parameter() async {
    await _testChecks(
      [
        _IsCheck('JSAny', 'T'),
        _IsCheck('JSObject', 'T'),
        _IsCheck('JSBoolean', 'T'),
        // This may or may not be an `is` check between unrelated types, so warn.
        _IsCheck('JSArray', 'T'),
      ],
      typeParameters: ['T extends JSObject'],
    );
  }

  test_typeParametersIs_js_type_parameter_is_js_type() async {
    await _testChecks(
      [
        _IsCheck('T', 'JSAny', lint: false, unnecessary: true),
        _IsCheck('T', 'JSObject', lint: false, unnecessary: true),
        _IsCheck('T', 'JSBoolean'),
        // This may or may not be an `is` check between unrelated types, so warn.
        _IsCheck('T', 'JSUint8List'),
      ],
      typeParameters: ['T extends JSObject'],
    );
  }

  test_typeParametersIs_js_type_parameter_is_js_type_parameter() async {
    await _testChecks(
      [
        _IsCheck('T', 'T', lint: false, unnecessary: true),
        _IsCheck('U', 'U', lint: false, unnecessary: true),
        _IsCheck('V', 'V', lint: false, unnecessary: true),
        _IsCheck('T', 'U'),
        _IsCheck('U', 'T'),
        _IsCheck('T', 'V'),
        _IsCheck('V', 'T'),
        _IsCheck('U', 'V'),
        _IsCheck('V', 'U'),
      ],
      typeParameters: [
        'T extends JSAny',
        'U extends JSArray',
        'V extends JSBoolean',
      ],
    );
  }

  test_typeParametersIs_nested_js_type_bound_is() async {
    await _testChecks(
      [
        // Type parameters may be instantiated with any subtype of their bound,
        // e.g. `T` and `U` with `List<JSUint8List>`, so like `JSObject is T`
        // where `T extends JSObject`, these may be checks between unrelated JS
        // interop types.
        _IsCheck('T', 'List<JSObject>'),
        _IsCheck('U', 'List<JSArray>'),
        _IsCheck('List<JSArray>', 'U'),
        _IsCheck('List<JSObject>', 'U'),
        _IsCheck('List<JSAny>', 'U'),
        _IsCheck('T', 'U'),
        _IsCheck('U', 'T'),
        // Upcasts from a type parameter are valid for every instantiation.
        _IsCheck('U', 'List<JSAny>', lint: false, unnecessary: true),
        _IsCheck('V', 'U', lint: false, unnecessary: true),
        _IsCheck('List<U>', 'List<U>', lint: false, unnecessary: true),
        // Checks between JS interop types and Dart types.
        _IsCheck('T', 'List<String>'),
        _IsCheck('List<String>', 'U'),
        // `FutureOr` bounds are compared through their alternatives.
        _IsCheck('JSAny', 'W'),
        _IsCheck('X', 'JSObject'),
        // `Y` and `Z` may be instantiated with a narrower type than `W` and
        // `Future<JSString>`.
        _IsCheck('W', 'FutureOr<Y>'),
        _IsCheck('Future<JSString>', 'FutureOr<Z>'),
        // Bounds are expanded as deeply as needed, including records and user
        // JS interop types.
        _IsCheck('L', 'List<List<JSObject>>'),
        _IsCheck('R', '(JSObject,)'),
        _IsCheck('M', 'List<B>'),
        _IsCheck('M', 'List<A>', lint: false, unnecessary: true),
        // Bounds that don't align have no nested type tests.
        _IsCheck('T', 'S', lint: false),
      ],
      typeParameters: [
        'T extends List<JSAny>',
        'U extends List<JSObject>',
        'V extends U',
        'W extends FutureOr<JSObject>',
        'X extends FutureOr<JSAny>',
        'Y extends W',
        'Z extends Future<JSString>',
        'L extends List<List<JSAny>>',
        'M extends List<A>',
        'R extends (JSAny,)',
        'S extends Set<JSObject>',
      ],
      typeDeclarations: [
        'extension type A(JSObject _) {}',
        'extension type B(JSObject _) {}',
      ],
    );
  }

  test_typeParametersIs_nested_user_interop_type_parameter_is_user_interop_type() async {
    await _testChecks(
      [
        _IsCheck('T', 'A?', lint: false, unnecessary: true),
        _IsCheck('U?', 'A'),
        _IsCheck('V', 'A?', lint: false, unnecessary: true),
        _IsCheck('W?', 'A'),
        _IsCheck('X', 'A', lint: false),
        _IsCheck('Y?', 'A'),
      ],
      typeParameters: [
        'T extends A',
        'U extends B?',
        'V extends T',
        'W extends U',
        'X extends T?',
        'Y extends U?',
      ],
      typeDeclarations: [
        r'''
      extension type A(JSObject _) {}
      ''',
        r'''
      extension type B(JSObject _) {}
      ''',
      ],
    );
  }

  test_typeParametersIs_unrelated_type_is_js_type_parameter() async {
    await _testChecks(
      [_IsCheck('String', 'T')],
      typeParameters: ['T extends JSAny'],
    );
  }

  test_typeParametersIs_unrelated_type_parameter_is_js_type() async {
    await _testChecks(
      [_IsCheck('T', 'JSAny'), _IsCheck('U', 'JSNumber')],
      typeParameters: ['T', 'U extends int'],
    );
  }

  test_typeParametersIs_user_interop_type_parameter_is() async {
    await _testChecks(
      [
        _IsCheck('T', 'JSAny', lint: false),
        _IsCheck('U', 'JSObject', lint: false),
        _IsCheck('T', 'JSUint8List'),
        _IsCheck('U', 'JSArray'),
        _IsCheck('JSAny', 'T'),
        _IsCheck('JSObject', 'U'),
        _IsCheck('JSUint8List', 'T'),
        _IsCheck('JSArray', 'U'),
        _IsCheck('T', 'A', lint: false, unnecessary: true),
        _IsCheck('T', 'B'),
        _IsCheck('U', 'A'),
        _IsCheck('U', 'B', lint: false, unnecessary: true),
        _IsCheck('A', 'T'),
        _IsCheck('A', 'U'),
        _IsCheck('B', 'T'),
        _IsCheck('B', 'U'),
        _IsCheck('T', 'U'),
        _IsCheck('U', 'T'),
      ],
      typeParameters: ['T extends A', 'U extends B'],
      typeDeclarations: [
        r'''
      extension type A(JSTypedArray _) {}
      ''',
        r'''
      @JS()
      @staticInterop
      class B {}
      ''',
      ],
    );
  }

  test_userInteropAs_js_type_as_user_interop_type() async {
    await _testCasts(
      [
        _AsCast('JSAny', 'A', lint: false),
        _AsCast('JSObject', 'A', lint: false),
        _AsCast('JSArray', 'A', lint: false),
        _AsCast('JSBoolean', 'A'),
      ],
      typeDeclarations: [
        r'''
      extension type A(JSObject _) {}
      ''',
      ],
    );
  }

  test_userInteropAs_nested_user_interop_type_argument_as() async {
    await _testCasts(
      [
        _AsCast('List<A>', 'List<A>', lint: false, unnecessary: true),
        _AsCast('List<A>', 'List<B>', lint: false),
        _AsCast('List<JSObject>', 'List<A>', lint: false),
        _AsCast('List<A>', 'List<JSObject>', lint: false),
        _AsCast('List<A>', 'List<D>'),
        _AsCast('(A,)', '(B,)', lint: false),
        _AsCast('FutureOr<A>', 'FutureOr<B>', lint: false),
        _AsCast('List<JSObject>', 'List<T>', lint: false),
        _AsCast('List<JSObject>', 'List<C>', lint: false),
        _AsCast('E', 'List<B>', lint: false),
        _AsCast('List<SubA>', 'List<A>', lint: false),
        _AsCast('List<A>', 'List<SubA>', lint: false),
        _AsCast('List<T>', 'List<A>', lint: false),
        _AsCast('List<T>', 'List<B>', lint: false),
      ],
      typeParameters: ['T extends A'],
      typeDeclarations: [
        r'''
      extension type A(JSObject _) {}
      ''',
        r'''
      extension type B(JSObject _) {}
      ''',
        r'''
      @JS()
      @staticInterop
      class C {}
      ''',
        r'''
      extension type D(JSBoolean _) {}
      ''',
        r'''
      extension type E(List<A> _) {}
      ''',
        r'''
      extension type SubA(JSObject _) implements A {}
      ''',
      ],
    );
  }

  test_userInteropAs_nested_user_interop_type_as_js_type() async {
    await _testCasts(
      [
        _AsCast('B', 'JSAny', lint: false),
        _AsCast('B', 'JSObject', lint: false),
        _AsCast('B', 'JSArray', lint: false),
        _AsCast('B', 'JSBoolean'),
      ],
      typeDeclarations: [
        r'''
      extension type A(JSObject _) implements JSObject {}
      ''',
        r'''
      extension type B(A _) implements A {}
      ''',
      ],
    );
  }

  test_userInteropAs_user_interop_type_as_js_type() async {
    await _testCasts(
      [
        _AsCast('A', 'JSAny', lint: false),
        _AsCast('A', 'JSObject', lint: false),
        _AsCast('A', 'JSArray', lint: false),
        _AsCast('A', 'JSBoolean'),
      ],
      typeDeclarations: [
        r'''
      extension type A(JSObject _) {}
      ''',
      ],
    );
  }

  test_userInteropAs_user_interop_type_as_user_interop_type() async {
    await _testCasts(
      [
        _AsCast('A', 'A', lint: false, unnecessary: true),
        _AsCast('A', 'B', lint: false),
        _AsCast('A', 'C'),
        _AsCast('B', 'A', lint: false),
        _AsCast('B', 'B', lint: false, unnecessary: true),
        _AsCast('B', 'C'),
        _AsCast('C', 'A'),
        _AsCast('C', 'B'),
        _AsCast('C', 'C', lint: false, unnecessary: true),
      ],
      typeDeclarations: [
        r'''
      extension type A(JSObject _) {}
      ''',
        r'''
      extension type B(JSObject _) implements A {}
      ''',
        r'''
      extension type C(JSBoolean _) {}
      ''',
      ],
    );
  }

  // Since A is an unrelated type, we warn users so they don't think a runtime
  // check is done to ensure the value actually is an A.
  test_userInteropIs_js_type_is_user_interop_type() async {
    await _testChecks(
      [
        _IsCheck('JSAny', 'A'),
        _IsCheck('JSObject', 'A'),
        _IsCheck('JSArray', 'A'),
        _IsCheck('JSBoolean', 'A'),
      ],
      typeDeclarations: [
        r'''
      extension type A(JSObject _) {}
      ''',
      ],
    );
  }

  test_userInteropIs_nested_user_interop_type_argument_is() async {
    await _testChecks(
      [
        _IsCheck('List<A>', 'List<A>', lint: false, unnecessary: true),
        _IsCheck('List<A>', 'List<B>'),
        _IsCheck('List<JSObject>', 'List<A>'),
        _IsCheck('List<A>', 'List<JSObject>', lint: false),
        _IsCheck('List<A>', 'List<D>'),
        _IsCheck('(A,)', '(B,)'),
        _IsCheck('FutureOr<A>', 'FutureOr<B>'),
        _IsCheck('List<JSObject>', 'List<T>'),
        _IsCheck('List<JSObject>', 'List<C>'),
        _IsCheck('E', 'List<B>'),
        _IsCheck('List<SubA>', 'List<A>', lint: false, unnecessary: true),
        _IsCheck('List<A>', 'List<SubA>'),
        _IsCheck('List<T>', 'List<A>', lint: false, unnecessary: true),
        _IsCheck('List<T>', 'List<B>'),
      ],
      typeParameters: ['T extends A'],
      typeDeclarations: [
        r'''
      extension type A(JSObject _) {}
      ''',
        r'''
      extension type B(JSObject _) {}
      ''',
        r'''
      @JS()
      @staticInterop
      class C {}
      ''',
        r'''
      extension type D(JSBoolean _) {}
      ''',
        r'''
      extension type E(List<A> _) {}
      ''',
        r'''
      extension type SubA(JSObject _) implements A {}
      ''',
      ],
    );
  }

  test_userInteropIs_nested_user_interop_type_is_js_type() async {
    await _testChecks(
      [
        _IsCheck('B', 'JSAny', lint: false, unnecessary: true),
        _IsCheck('B', 'JSObject', lint: false, unnecessary: true),
        _IsCheck('B', 'JSArray'),
        _IsCheck('B', 'JSBoolean'),
      ],
      typeDeclarations: [
        r'''
      extension type A(JSObject _) implements JSObject {}
      ''',
        r'''
      extension type B(A _) implements A {}
      ''',
      ],
    );
  }

  test_userInteropIs_user_interop_type_is_js_type() async {
    await _testChecks(
      [
        _IsCheck('A', 'JSAny', lint: false),
        _IsCheck('A', 'JSObject', lint: false),
        _IsCheck('A', 'JSArray'),
        _IsCheck('A', 'JSBoolean'),
      ],
      typeDeclarations: [
        r'''
      extension type A(JSObject _) {}
      ''',
      ],
    );
  }

  test_userInteropIs_user_interop_type_is_user_interop_type() async {
    await _testChecks(
      [
        _IsCheck('A', 'A', lint: false, unnecessary: true),
        _IsCheck('A', 'B'),
        _IsCheck('A', 'C'),
        _IsCheck('B', 'A', lint: false, unnecessary: true),
        _IsCheck('B', 'B', lint: false, unnecessary: true),
        _IsCheck('B', 'C'),
        _IsCheck('C', 'A'),
        _IsCheck('C', 'B'),
        _IsCheck('C', 'C', lint: false, unnecessary: true),
      ],
      typeDeclarations: [
        r'''
      extension type A(JSObject _) {}
      ''',
        r'''
      extension type B(JSObject _) implements A {}
      ''',
        r'''
      extension type C(JSBoolean _) {}
      ''',
      ],
    );
  }

  test_wasmIncompatibleTypesAs_dart_html_type_as_js_type() async {
    await _testCasts([
      _AsCast('Event', 'JSAny', lint: false),
      _AsCast('Event', 'JSString', lint: false),
      _AsCast('Event', 'JSObject', lint: false),
    ]);
  }

  test_wasmIncompatibleTypesAs_js_type_as_dart_html_type() async {
    await _testCasts([
      _AsCast('JSString', 'Event', lint: false),
      _AsCast('JSString', 'Window', lint: false),
      _AsCast('JSAny', 'FutureOr<Window>', lint: false),
    ]);
  }

  test_wasmIncompatibleTypesAs_js_type_as_package_js_type() async {
    await _testCasts(
      [
        _AsCast('JSAny', 'A', lint: false),
        _AsCast('JSString', 'B', lint: false),
      ],
      typeDeclarations: [
        r'''
      @js.JS()
      class A {}
      ''',
        r'''
      @js.JS()
      @js.staticInterop
      class B {}''',
      ],
    );
  }

  test_wasmIncompatibleTypesAs_js_type_parameter_as() async {
    await _testCasts(
      [
        _AsCast('T', 'JSAny', lint: false),
        _AsCast('U', 'JSObject', lint: false),
        _AsCast('JSString', 'T', lint: false),
        _AsCast('JSString', 'U', lint: false),
      ],
      typeParameters: ['T extends A', 'U extends Event'],
      typeDeclarations: [
        r'''
      @js.JS()
      class A {}
      ''',
      ],
    );
  }

  test_wasmIncompatibleTypesAs_package_js_type_as_js_type() async {
    await _testCasts(
      [
        _AsCast('A', 'JSBoolean', lint: false),
        _AsCast('B', 'JSString', lint: false),
      ],
      typeDeclarations: [
        r'''
      @js.JS()
      class A {}
      ''',
        r'''
      @js.JS()
      @js.staticInterop
      class B {}''',
      ],
    );
  }

  test_wasmIncompatibleTypesIs_dart_html_type_is_js_type() async {
    await _testChecks([
      _IsCheck('Event', 'JSAny', lint: false),
      _IsCheck('Event', 'JSString', lint: false),
      _IsCheck('Event', 'JSObject', lint: false),
    ]);
  }

  test_wasmIncompatibleTypesIs_js_type_is_dart_html_type() async {
    await _testChecks([
      _IsCheck('JSString', 'Event', lint: false),
      _IsCheck('JSString', 'Window', lint: false),
      _IsCheck('JSAny', 'FutureOr<Window>', lint: false),
    ]);
  }

  test_wasmIncompatibleTypesIs_js_type_is_package_js_type() async {
    await _testChecks(
      [
        _IsCheck('JSAny', 'A', lint: false),
        _IsCheck('JSString', 'B', lint: false),
      ],
      typeDeclarations: [
        r'''
      @js.JS()
      class A {}
      ''',
        r'''
      @js.JS()
      @js.staticInterop
      class B {}''',
      ],
    );
  }

  test_wasmIncompatibleTypesIs_js_type_parameter_is() async {
    await _testChecks(
      [
        _IsCheck('T', 'JSAny', lint: false),
        _IsCheck('U', 'JSObject', lint: false),
        _IsCheck('JSString', 'T', lint: false),
        _IsCheck('JSString', 'U', lint: false),
      ],
      typeParameters: ['T extends A', 'U extends Event'],
      typeDeclarations: [
        r'''
      @js.JS()
      class A {}
      ''',
      ],
    );
  }

  test_wasmIncompatibleTypesIs_package_js_type_is_js_type() async {
    await _testChecks(
      [
        _IsCheck('A', 'JSBoolean', lint: false),
        _IsCheck('B', 'JSString', lint: false),
      ],
      typeDeclarations: [
        r'''
      @js.JS()
      class A {}
      ''',
        r'''
      @js.JS()
      @js.staticInterop
      class B {}''',
      ],
    );
  }

  /// Given a list of JS interop [typeTests], constructs code to execute a type
  /// test for each entry and then asserts that the lint and warning
  /// expectations were correct for each type test.
  ///
  /// If [typeParameters] is not empty, declares the type parameters in the
  /// function executing the tests.
  ///
  /// If [typeDeclarations] is not empty, declares the types before the function
  /// executing the tests.
  ///
  /// If [cast] is true, uses `as` for the type test. Otherwise, uses `is`.
  Future<void> _assertDiagnosticsWithTypeTests(
    List<_TypeTest> typeTests, {
    required List<String> typeParameters,
    required List<String> typeDeclarations,
    required bool cast,
  }) {
    var lints = <ExpectedDiagnostic>[];
    var code = StringBuffer(
      "// ignore: unused_import\nimport 'dart:async';\n"
      "// ignore: unused_import\nimport 'dart:html' hide JS;\n"
      "// ignore: unused_import\nimport 'dart:js';\n"
      "// ignore: unused_import\nimport 'dart:js_interop';\n"
      "// ignore: unused_import\nimport 'package:js/js.dart' as js;\n",
    );
    for (var typeDeclaration in typeDeclarations) {
      code.write('$typeDeclaration\n');
    }
    code.write('void foo');
    if (typeParameters.isNotEmpty) code.write('<${typeParameters.join(',')}>');
    code.write('(');
    var tempVarCount = 1;
    for (var typeTest in typeTests) {
      code.write('${typeTest.valueType} t${tempVarCount++}, ');
    }
    code.write(') {\n');
    tempVarCount = 1;
    for (var typeTest in typeTests) {
      var test = 't${tempVarCount++} ${cast ? 'as' : 'is'} ${typeTest.type}';
      if (typeTest.lint) {
        lints.add(
          lint(
            code.length,
            test.length,
            messageContainsAll: [
              if (typeTest.dartJs)
                "involves both a 'dart:js_interop' type and a 'dart:js' type",
            ],
          ),
        );
      }
      if (typeTest.unnecessary) {
        if (cast) {
          lints.add(error(diag.unnecessaryCast, code.length, test.length));
        } else {
          lints.add(
            error(diag.unnecessaryTypeCheckTrue, code.length, test.length),
          );
        }
      }
      code.write('$test;\n');
    }
    code.write('}\n');
    return assertDiagnostics(code.toString(), lints);
  }

  Future<void> _testCasts(
    List<_AsCast> typeTests, {
    List<String> typeParameters = const [],
    List<String> typeDeclarations = const [],
  }) => _assertDiagnosticsWithTypeTests(
    typeTests,
    typeParameters: typeParameters,
    typeDeclarations: typeDeclarations,
    cast: true,
  );

  Future<void> _testChecks(
    List<_IsCheck> typeTests, {
    List<String> typeParameters = const [],
    List<String> typeDeclarations = const [],
  }) => _assertDiagnosticsWithTypeTests(
    typeTests,
    typeDeclarations: typeDeclarations,
    typeParameters: typeParameters,
    cast: false,
  );
}

/// Represents an `as` cast from a value of type [valueType] to [type].
final class _AsCast extends _TypeTest {
  new(
    super.valueType,
    super.type, {
    super.lint,
    super.unnecessary,
    super.dartJs,
  });
}

/// Represents an `is` check against [type] where the value is of type
/// [valueType].
final class _IsCheck extends _TypeTest {
  new(
    super.valueType,
    super.type, {
    super.lint,
    super.unnecessary,
    super.dartJs,
  });
}

/// Represents a type test using a runtime check.
abstract class _TypeTest {
  String valueType;
  String type;

  /// Whether this type test should emit a lint.
  bool lint;

  /// Whether this type test was trivially true, which determines whether the
  /// test should ignore the related warning.
  bool unnecessary;

  /// Whether the emitted lint is expected to be the one for type tests between
  /// a `dart:js_interop` type and a `dart:js` type.
  ///
  /// Only relevant if [lint] is true.
  bool dartJs;

  new(
    this.valueType,
    this.type, {
    this.lint = true,
    this.unnecessary = false,
    this.dartJs = false,
  });
}
