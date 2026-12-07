// Copyright (c) 2020, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:io';

import 'configuration.dart';
import 'utils.dart';

// Returns false if build failed.
Future<bool> buildConfigurations(List<TestConfiguration> configurations) async {
  final startTime = DateTime.now();

  final buildTargets = <String>{};
  final modes = <Mode>{};
  final architectures = <Architecture>{};
  final systems = <System>{};
  final sanitizers = <Sanitizer>{};
  var dartDynamicModules = false;
  for (final configuration in configurations) {
    if (!configuration.build) {
      continue;
    }
    final inner = configuration.configuration;
    buildTargets.addAll(_selectBuildTargets(inner));
    modes.add(inner.mode);
    architectures.add(inner.architecture);
    systems.add(inner.system);
    sanitizers.add(inner.sanitizer);
    if (inner.compiler == Compiler.modAot) {
      dartDynamicModules = true;
    }
  }

  if (buildTargets.isEmpty) {
    print('No build targets found.');
    return true;
  }

  if (systems.length > 1) {
    print('Unimplemented: building for multiple systems ${systems.join(',')}');
    exit(1);
  }

  final system = systems.single;
  final osFlags = <String>[];
  if (system == System.android) {
    osFlags.addAll(['--os', 'android']);
  } else if (system == System.fuchsia) {
    osFlags.addAll(['--os', 'fuchsia']);
  } else {
    final host = System.find(Platform.operatingSystem);
    if (system != host) {
      print('Unimplemented: running tests for $system on $host');
      exit(1);
    }
  }

  final command = [
    'tools/build.py',
    '--mode',
    modes.join(','),
    '--arch',
    architectures.join(','),
    '--sanitizer',
    sanitizers.join(','),
    if (dartDynamicModules) '--dart-dynamic-modules',
    ...osFlags,
    ...buildTargets,
  ];
  print('Running command: python3 ${command.join(' ')}');

  final process = await Process.start('python3', command);
  stdout.nonBlocking.addStream(process.stdout);
  stderr.nonBlocking.addStream(process.stderr);
  final exitCode = await process.exitCode;
  if (exitCode != 0) {
    print('exit code: $exitCode');
  }

  final buildTime = niceTime(DateTime.now().difference(startTime));
  print('--- Build time: $buildTime ---');

  return exitCode == 0;
}

List<String> _selectBuildTargets(Configuration inner) {
  final compiler = inner.compiler;
  const targetsForCompilers = {
    Compiler.dartk: ['runtime'],
    Compiler.dartResident: ['runtime'],
    Compiler.dartkp: ['runtime', 'runtime_precompiled'],
    Compiler.modAot: ['runtime', 'modular_aot_compiler'],
    Compiler.appJitk: ['runtime'],
    Compiler.fasta: ['front-end_bot'],
    Compiler.ddc: ['ddc_stable_test'],
    Compiler.dart2js: ['dart2js_bot'],
    Compiler.dart2wasm: ['dart2wasm_bot'],
    Compiler.dart2wasmDev: ['dart2wasm_dev'],
    Compiler.dart2analyzer: ['analyzer_bot'],
    Compiler.specParser: <String>[],
  };
  final result = [...targetsForCompilers[compiler]!];

  if (compiler == Compiler.dartkp &&
      [
        Architecture.arm,
        Architecture.arm64,
        Architecture.arm_x64,
      ].contains(inner.architecture)) {
    result.add('gen_snapshot');
  }
  if ([Mode.release, Mode.product].contains(inner.mode) &&
      [Compiler.dartkp, Compiler.dartk].contains(compiler) &&
      [
        Architecture.arm64,
        Architecture.x64,
        Architecture.arm64c,
        Architecture.x64c,
        Architecture.simarm64,
        Architecture.simarm64c,
      ].contains(inner.architecture) &&
      [System.linux, System.android].contains(inner.system)) {
    result.add('analyze_snapshot');
  }

  if (compiler == Compiler.dart2wasm && inner.useSdk) {
    result.add('create_sdk');
  }

  if (compiler == Compiler.ddc) {
    if (inner.ddcOptions.contains('--canary')) {
      result
        ..remove('ddc_stable_test')
        ..add(inner.useSdk ? 'ddc_canary_test' : 'ddc_canary_test_local');
    } else if (!inner.useSdk) {
      result
        ..remove('ddc_stable_test')
        ..add('ddc_stable_test_local');
    }
  }

  return result;
}
