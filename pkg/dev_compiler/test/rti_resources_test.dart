// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:dev_compiler/dev_compiler.dart';
import 'package:test/test.dart';

import 'memory_compiler.dart';

const _source = '''
abstract class Base<T> {}
abstract class MidA<T> implements Base<T> {}
abstract class MidB implements Base<int> {}
class Leaf implements MidA<int>, MidB {}

void main() {
  Leaf();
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
    test('deduplicates addRtiResources tags (canary=$canary)', () async {
      var js = await _compile(canary: canary);
      var match = RegExp(r'dart\.addRtiResources\(main\.Leaf, \[([^\]]+)\]\)')
          .firstMatch(js);
      expect(match, isNotNull);

      var tags = RegExp(r'"([^"]+)"')
          .allMatches(match!.group(1)!)
          .map((m) => m.group(1)!)
          .toList();
      expect(
        tags,
        unorderedEquals(['main|Leaf', 'main|MidA', 'main|MidB', 'main|Base']),
      );
    });
  }
}
