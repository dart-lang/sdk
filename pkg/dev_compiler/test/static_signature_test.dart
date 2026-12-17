// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:dev_compiler/dev_compiler.dart';
import 'package:kernel/ast.dart' show Component;
import 'package:test/test.dart';

import 'memory_compiler.dart';

const _staticOnlySource = '''
class StaticBase {}
class StaticFieldType extends StaticBase {}
class StaticGetterType {}
class StaticSetterType {}
class StaticListElem {}
''';

const _instanceSource = '''
class InstanceFieldType {}
''';

const _mainSource = '''
import 'static_only.dart';
import 'instance.dart';

class Foo {
  static StaticFieldType? field;
  static List<StaticListElem>? listField;
  static StaticGetterType? get getter => null;
  static set setter(StaticSetterType? _) {}
  static void method() {}

  InstanceFieldType? instanceField;
}

void main() {
  Foo();
}
''';

Future<String> _compile({required bool canary}) async {
  var entryPoint = memoryDirectory.resolve('main.dart');
  var MemoryComponentResult(:ddcResult, :errors) = await componentFromMemory({
    'static_only.dart': _staticOnlySource,
    'instance.dart': _instanceSource,
    'main.dart': _mainSource,
  }, entryPoint);
  expect(errors, isEmpty);

  var mainLib = ddcResult.compiledLibraries.libraries.singleWhere(
    (l) => l.importUri == entryPoint,
  );
  var mainComponent = Component(libraries: [mainLib]);
  var options = Options(
    moduleName: 'test',
    canaryFeatures: canary,
    moduleFormats: [ModuleFormat.ddc],
  );
  var importToSummary = {
    for (var lib in ddcResult.compiledLibraries.libraries)
      if (lib != mainLib) lib: ddcResult.compiledLibraries,
  };
  var summaryToModule = {ddcResult.compiledLibraries: 'deps'};
  var compiler = options.emitLibraryBundle
      ? LibraryBundleCompiler(
          ddcResult.component,
          ddcResult.classHierarchy,
          options,
          importToSummary,
          summaryToModule,
        )
      : ProgramCompiler(
          ddcResult.component,
          ddcResult.classHierarchy,
          options,
          importToSummary,
          summaryToModule,
        );
  var module = compiler.emitModule(mainComponent);
  var format = options.emitLibraryBundle
      ? ModuleFormat.ddcLibraryBundle
      : ModuleFormat.ddc;
  return jsProgramToCode(module, format, component: mainComponent).code;
}

void main() {
  for (var canary in [false, true]) {
    test('skips discarded types for static signatures '
        '(canary=$canary)', () async {
      var js = await _compile(canary: canary);
      var recipes = RegExp(
        r'dart\.constFn\(dart_rti\._Universe\.eval\('
        r'dart\.typeUniverse, "([^"]+)", true\)\)',
      ).allMatches(js).map((m) => m.group(1)!).toList();

      expect(recipes, contains('instance|InstanceFieldType?'));
      expect(recipes, isNot(anyElement(contains('StaticFieldType'))));
      expect(recipes, isNot(anyElement(contains('StaticListElem'))));
      expect(recipes, isNot(anyElement(contains('StaticGetterType'))));
      expect(recipes, isNot(anyElement(contains('StaticSetterType'))));

      // Discarded static field types should not pollute the URI table or
      // type hierarchy rules either.
      expect(js, contains('"memory:///instance.dart"'));
      expect(js, isNot(contains('static_only.dart')));
      expect(js, isNot(contains('StaticBase')));

      // Static member name lists and immediate targets are still emitted.
      expect(
        js,
        contains(
          'dart.setStaticFieldSignature('
          "main.Foo, () => ['field', 'listField'])",
        ),
      );
      expect(
        js,
        contains("dart.setStaticGetterSignature(main.Foo, () => ['getter'])"),
      );
      expect(
        js,
        contains("dart.setStaticSetterSignature(main.Foo, () => ['setter'])"),
      );
      expect(
        js,
        contains("dart.setStaticMethodSignature(main.Foo, () => ['method'])"),
      );
      var mainUri = memoryDirectory.resolve('main.dart');
      expect(js, contains('method: "$mainUri:Foo"'));
    });
  }
}
