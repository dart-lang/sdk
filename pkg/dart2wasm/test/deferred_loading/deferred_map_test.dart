// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:expect/expect.dart';
import 'package:path/path.dart' as path;

import '../util.dart';

const String helperJsLoadIdLookupToken = 'LOAD_ID_LOOKUP';
const String helperJsModuleDirToken = 'MODULE_DIR';

final String goldenPath =
    '${path.dirname(Platform.script.path)}/data/deferred_map.golden.json';
final String mainDart = '${path.dirname(Platform.script.path)}/data/main.dart';
final String helperJs = '${path.dirname(Platform.script.path)}/helper.js';

const String updateExpectationsFlag = 'update-expectations';

Future<void> main(List<String> args) async {
  final parser = ArgParser()
    ..addFlag(
      updateExpectationsFlag,
      abbr: 'u',
      negatable: false,
      help: 'Updates expectation files.',
    );
  final argsResult = parser.parse(args);
  if (argsResult.rest.isNotEmpty) {
    print('Unknown arguments: ${argsResult.rest.join(' ')}');
    print('Usage:\n${parser.usage}');
    exit(1);
  }

  await withTempDir((tmpDirPath) async {
    final tmpDir = File(tmpDirPath);
    final deferredMapUri = tmpDir.uri.resolve('deferred_map.json');
    final outFilename = '${tmpDir.path}/out.wasm';
    // Compile the test
    await run([
      dartAotExecutable,
      dart2wasmSnapshot,
      mainDart,
      '--platform=$platformDill',
      '--enable-deferred-loading',
      '--deferred-map=$deferredMapUri',
      outFilename,
    ]);

    final deferredMapContent = await File.fromUri(deferredMapUri)
        .readAsString();
    final goldenFile = File(goldenPath);

    if (argsResult.flag(updateExpectationsFlag)) {
      print('Updating golden:\n$deferredMapContent');
      await goldenFile.writeAsString(deferredMapContent);
      return;
    }

    // Ensure the deferred map JSON matches the golden.
    if (!goldenFile.existsSync()) {
      print('Expected golden file $goldenPath to exist.');
      print(
        'To update all expectations, run:\n\n  '
        '${runScriptWithFlagMessage(updateExpectationsFlag)}',
      );
      Expect.fail('Missing golden file: $goldenPath');
    }
    final expectedDeferredMapContent = await goldenFile.readAsString();
    if (expectedDeferredMapContent != deferredMapContent) {
      print('Expected deferred map content to match $goldenPath.');
      print(
        'To update all expectations, run:\n\n  '
        '${runScriptWithFlagMessage(updateExpectationsFlag)}',
      );
      Expect.equals(expectedDeferredMapContent, deferredMapContent);
    }

    // Extract a map from each load ID to its corresponding module.
    final loadIdToModules = <String, List<String>>{};
    final json = const JsonDecoder().convert(deferredMapContent);
    (json as Map).forEach((_, info) {
      ((info as Map)['imports'] as Map).forEach((loadId, modules) {
        loadIdToModules[loadId] = (modules as List).cast<String>();
      });
    });

    // Emitted deferred modules must be the same as modules referenced in the
    // deferred map.
    final referencedModules = loadIdToModules.values.expand((m) => m).toSet();
    final emittedDeferredModules = Directory(tmpDirPath)
        .listSync()
        .whereType<File>()
        .map((f) => path.basename(f.path))
        .where(
          (name) => name.startsWith('out_module') && name.endsWith('.wasm'),
        )
        .toSet();
    Expect.setEquals(referencedModules, emittedDeferredModules);

    // Fill in the helper JS file with the module mapping.
    final loadIdLookup = const JsonEncoder().convert(loadIdToModules);
    final helpersTemplate = await File(helperJs).readAsString();
    final populatedHelperJs = helpersTemplate
        .replaceAll(helperJsLoadIdLookupToken, loadIdLookup)
        .replaceAll(helperJsModuleDirToken, tmpDir.path);

    final helperFile = File.fromUri(tmpDir.uri.resolve('helper.js'));
    await helperFile.writeAsString(populatedHelperJs);

    // Load the helper JS and run the compiled code
    await run([
      'pkg/dart2wasm/tool/run_benchmark',
      helperFile.path,
      outFilename,
    ]);
  });
}
