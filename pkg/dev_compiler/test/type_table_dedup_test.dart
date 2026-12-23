// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:dev_compiler/dev_compiler.dart';
import 'package:dev_compiler/src/js_ast/js_ast.dart' as js_ast;
import 'package:dev_compiler/src/kernel/type_table.dart';
import 'package:kernel/ast.dart' as ir;
import 'package:test/test.dart';

import 'memory_compiler.dart';

const _source = '''
import 'dart:async';
import 'dart:js_interop';

extension type StrA(String _) {}
extension type StrB(String _) {}

extension type JsA(JSObject _) implements JSObject {}
extension type JsB(JSObject _) implements JSObject {}

@JS()
@staticInterop
class StaticA {}

@JS()
@staticInterop
class StaticB {}

void sink(Object? x) {}

void fVoid() {}
FutureOr<void> fFutureOrVoid() {}

void main() {
  sink(StrA);
  sink(StrB);
  sink(String);
  sink(JsA);
  sink(JsB);
  sink(StaticA);
  sink(StaticB);
  sink(JSObject);
  sink(fVoid);
  sink(fFutureOrVoid);
  sink(<JsA>[]);
  sink(<JsB>[]);
}
''';

Future<String> _compile({required bool canary}) async {
  var entryPoint = memoryDirectory.resolve('main.dart');
  var MemoryComponentResult(:ddcResult, :errors) = await componentFromMemory({
    'main.dart': _source,
  }, entryPoint);
  expect(errors, isEmpty);

  var options = Options(
    moduleName: 'test',
    canaryFeatures: canary,
    moduleFormats: [ModuleFormat.ddc],
  );
  var compiler = options.emitLibraryBundle
      ? LibraryBundleCompiler(
          ddcResult.component,
          ddcResult.classHierarchy,
          options,
          {},
          {},
        )
      : ProgramCompiler(
          ddcResult.component,
          ddcResult.classHierarchy,
          options,
          {},
          {},
        );
  var module = compiler.emitModule(ddcResult.compiledLibraries);
  var format = options.emitLibraryBundle
      ? ModuleFormat.ddcLibraryBundle
      : ModuleFormat.ddc;
  return jsProgramToCode(
    module,
    format,
    component: ddcResult.compiledLibraries,
  ).code;
}

void main() {
  for (var canary in [false, true]) {
    test('deduplicates type table entries (canary=$canary)', () async {
      var js = await _compile(canary: canary);
      var recipes = RegExp(
        r'dart\.constFn\(dart_rti\._Universe\.eval\('
        r'dart\.typeUniverse, "([^"]+)", true\)\)',
      ).allMatches(js).map((m) => m.group(1)!).toList();

      // Verify the expected normalized recipes were matched and emitted so the
      // uniqueness check below cannot pass vacuously.
      expect(recipes, contains('core|String'));
      expect(recipes, contains('_interceptors|JSObject'));
      expect(recipes, contains('~()'));
      expect(recipes.toSet().length, recipes.length);
    });
  }

  test('keeps distinct recipes for the same DartType', () {
    var table = TypeTable(
      'T',
      (code, [args = const []]) => js_ast.js.call('dart.$code', args),
    );
    var exact = table
        .nameType(const ir.DynamicType(), js_ast.js.call('rExact'), 'exact')
        .toString();
    var erased = table
        .nameType(const ir.DynamicType(), js_ast.js.call('rAny'), 'any')
        .toString();
    var reused = table
        .nameType(const ir.VoidType(), js_ast.js.call('rAny'), 'any')
        .toString();

    expect(exact, isNot(erased));
    expect(reused, erased);

    var emitted = js_ast.Block(table.dischargeBoundTypes()).toString();
    expect('rExact'.allMatches(emitted).length, 1);
    expect('rAny'.allMatches(emitted).length, 1);
  });
}
