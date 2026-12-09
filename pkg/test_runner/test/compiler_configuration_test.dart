// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:io';

import 'package:expect/expect.dart';
import 'package:test_runner/src/command.dart';
import 'package:test_runner/src/compiler_configuration.dart';

import 'utils.dart';

void main() {
  testCoffFiltersSaveDebuggingInfo();
  testElfKeepsSaveDebuggingInfo();
  testCoffRemovesObjectFile();
  testCoffLinkTargetRequiresX64();
  testCoffSplitsLoadingUnits();
  testCoffLinksEachLoadingUnit();
  testDeprecatedJsInteropInjectionForDart2js();
  testDeprecatedJsInteropInjectionForDdc();
  testDeprecatedJsInteropNotInjectedForDart2wasm();
  testFastaPrecompiledCfe();
}

void testCoffFiltersSaveDebuggingInfo() {
  final command = _precompilerCommandFor(
    [
      '--system=win',
      '--arch=x64',
      '--compiler=dartkp',
      '--runtime=dart_precompiled',
      '--gen-snapshot-format=coff',
    ],
    ['--dwarf-stack-traces', '--save-debugging-info=C:/tmp/debug.so'],
  );

  Expect.isTrue(command.arguments.contains('--dwarf-stack-traces'));
  Expect.isFalse(
    command.arguments.any((argument) {
      return argument.startsWith('--save-debugging-info');
    }),
  );
}

void testElfKeepsSaveDebuggingInfo() {
  final command = _precompilerCommandFor(
    [
      '--system=linux',
      '--arch=x64',
      '--compiler=dartkp',
      '--runtime=dart_precompiled',
      '--gen-snapshot-format=elf',
    ],
    ['--dwarf-stack-traces', '--save-debugging-info=/tmp/debug.so'],
  );

  Expect.isTrue(command.arguments.contains('--dwarf-stack-traces'));
  Expect.isTrue(
    command.arguments.contains('--save-debugging-info=/tmp/debug.so'),
  );
}

void testCoffRemovesObjectFile() {
  if (!Platform.isWindows) return;

  final artifact = _compilationArtifactFor([
    '--system=win',
    '--arch=x64',
    '--compiler=dartkp',
    '--runtime=dart_precompiled',
    '--gen-snapshot-format=coff',
  ], []);

  Expect.listEquals([
    'vm_compile_to_kernel',
    'precompiler',
    'remove_kernel_file',
    'link_coff',
    'remove_coff_object_file',
  ], artifact.commands.map((command) => command.displayName).toList());

  final removeObjectFileCommand = artifact.commands.last as ProcessCommand;
  Expect.equals('cmd.exe', removeObjectFileCommand.executable);
  Expect.listEquals([
    '/c',
    'del',
    r'\tmp\out\out.obj',
    r'\tmp\out\out.obj-*.part.obj',
  ], removeObjectFileCommand.arguments);
}

void testCoffLinkTargetRequiresX64() {
  if (!Platform.isWindows) return;

  final command = _coffLinkCommandFor('x64');
  Expect.isTrue(command.arguments.contains('--target=x86_64-windows'));

  Expect.throws(() {
    runZoned(
      () => _coffLinkCommandFor('arm64'),
      zoneSpecification: ZoneSpecification(print: (_, _, _, _) {}),
    );
  });
}

void testCoffSplitsLoadingUnits() {
  final command = _precompilerCommandFor([
    '--system=win',
    '--arch=x64',
    '--compiler=dartkp',
    '--runtime=dart_precompiled',
    '--gen-snapshot-format=coff',
  ], []);

  Expect.isTrue(
    command.arguments.any((argument) {
      return argument.startsWith('--loading-unit-manifest=') &&
          argument.endsWith('loading_units.json');
    }),
  );
}

void testCoffLinksEachLoadingUnit() {
  if (!Platform.isWindows) return;

  final command = _coffLinkCommandFor('x64', {'TEST_ENV': 'expected_value'});
  Expect.equals('link_coff', command.displayName);
  Expect.equals(Platform.resolvedExecutable, command.executable);
  Expect.listEquals([
    'pkg/vm/tool/link_coff.dart',
    r'--linker=buildtools\win-x64\clang\bin\clang.exe',
    r'--manifest=\tmp\out\loading_units.json',
    r'--output=\tmp\out\out.dll',
    '--',
    '--target=x86_64-windows',
    '-nostdlib',
    '-Wl,/NOENTRY',
    '-Wl,/DEBUG',
    '-shared',
  ], command.arguments);
  Expect.mapEquals({
    'TEST_ENV': 'expected_value',
  }, command.environmentOverrides);
}

ProcessCommand _precompilerCommandFor(
  List<String> configurationOptions,
  List<String> vmOptions,
) {
  final configuration = makeConfiguration(configurationOptions, 'language');
  final testFile = createTestFile(
    source: '',
    path: 'coff_debug_info_test.dart',
  );
  final compilerConfiguration =
      configuration.compilerConfiguration as PrecompilerCompilerConfiguration;
  final arguments = compilerConfiguration.computeCompilerArguments(
    testFile,
    vmOptions,
    [testFile.path.toNativePath()],
  );
  return compilerConfiguration.computeGenSnapshotCommand(
        '/tmp/out',
        arguments,
        {},
      )
      as ProcessCommand;
}

CommandArtifact _compilationArtifactFor(
  List<String> configurationOptions,
  List<String> vmOptions,
) {
  final configuration = makeConfiguration(configurationOptions, 'language');
  final testFile = createTestFile(source: '', path: 'coff_artifact_test.dart');
  final compilerConfiguration =
      configuration.compilerConfiguration as PrecompilerCompilerConfiguration;
  final arguments = compilerConfiguration.computeCompilerArguments(
    testFile,
    vmOptions,
    [testFile.path.toNativePath()],
  );
  return compilerConfiguration.computeCompilationArtifact(
    '/tmp/out',
    arguments,
    {},
  );
}

ProcessCommand _coffLinkCommandFor(
  String architecture, [
  Map<String, String> environmentOverrides = const {},
]) {
  final configuration = makeConfiguration([
    '--system=win',
    '--arch=$architecture',
    '--compiler=dartkp',
    '--runtime=dart_precompiled',
    '--gen-snapshot-format=coff',
  ], 'language');
  final compilerConfiguration =
      configuration.compilerConfiguration as PrecompilerCompilerConfiguration;
  return compilerConfiguration.computeCoffLinkCommand(
        '/tmp/out',
        environmentOverrides,
      )
      as ProcessCommand;
}

void testDeprecatedJsInteropInjectionForDart2js() {
  final configuration = makeConfiguration([
    '--compiler=dart2js',
    '--runtime=d8',
  ], 'lib');
  final compilerConfiguration = configuration.compilerConfiguration;

  for (final path in ['html/foo_test.dart', 'js/bar_test.dart']) {
    final testFile = createTestFile(source: '', suite: 'lib', path: path);
    final args = compilerConfiguration.computeCompilerArguments(testFile, [], [
      testFile.path.toNativePath(),
    ]);
    Expect.isTrue(args.contains('--deprecated-js-interop'), '$path: $args');
  }

  for (final path in [
    'js_interop/foo_test.dart',
    'js_interop_unsafe/bar_test.dart',
  ]) {
    final testFile = createTestFile(source: '', suite: 'lib', path: path);
    final args = compilerConfiguration.computeCompilerArguments(testFile, [], [
      testFile.path.toNativePath(),
    ]);
    Expect.isFalse(args.contains('--deprecated-js-interop'), '$path: $args');
  }

  final co19HtmlTest = createTestFile(
    source: '',
    suite: 'co19',
    path: 'LibTest/html/Document/foo_t01.dart',
  );
  final co19HtmlArgs = compilerConfiguration.computeCompilerArguments(
    co19HtmlTest,
    [],
    [co19HtmlTest.path.toNativePath()],
  );
  Expect.isTrue(
    co19HtmlArgs.contains('--deprecated-js-interop'),
    '$co19HtmlArgs',
  );

  final co19JsInteropTest = createTestFile(
    source: '',
    suite: 'co19',
    path: 'LibTest/js_interop/foo_t01.dart',
  );
  final co19JsInteropArgs = compilerConfiguration.computeCompilerArguments(
    co19JsInteropTest,
    [],
    [co19JsInteropTest.path.toNativePath()],
  );
  Expect.isFalse(
    co19JsInteropArgs.contains('--deprecated-js-interop'),
    '$co19JsInteropArgs',
  );

  // Respects explicit --no-deprecated-js-interop without duplicating.
  final optOutTest = createTestFile(
    source: '// dart2jsOptions=--no-deprecated-js-interop\n',
    suite: 'lib',
    path: 'html/opt_out_test.dart',
  );
  final optOutArgs = compilerConfiguration.computeCompilerArguments(
    optOutTest,
    [],
    [optOutTest.path.toNativePath()],
  );
  Expect.isFalse(optOutArgs.contains('--deprecated-js-interop'), '$optOutArgs');
  Expect.isTrue(
    optOutArgs.contains('--no-deprecated-js-interop'),
    '$optOutArgs',
  );

  // Does not duplicate explicit --deprecated-js-interop.
  final optInTest = createTestFile(
    source: '// dart2jsOptions=--deprecated-js-interop\n',
    suite: 'lib',
    path: 'html/opt_in_test.dart',
  );
  final optInArgs = compilerConfiguration.computeCompilerArguments(
    optInTest,
    [],
    [optInTest.path.toNativePath()],
  );
  Expect.equals(
    1,
    optInArgs.where((a) => a == '--deprecated-js-interop').length,
    '$optInArgs',
  );
}

void testDeprecatedJsInteropInjectionForDdc() {
  final configuration = makeConfiguration([
    '--compiler=ddc',
    '--runtime=d8',
  ], 'lib');
  final compilerConfiguration = configuration.compilerConfiguration;

  for (final path in ['html/foo_test.dart', 'js/bar_test.dart']) {
    final testFile = createTestFile(source: '', suite: 'lib', path: path);
    final args = compilerConfiguration.computeCompilerArguments(testFile, [], [
      testFile.path.toNativePath(),
    ]);
    Expect.isTrue(args.contains('--deprecated-js-interop'), '$path: $args');
  }

  final jsInteropTest = createTestFile(
    source: '',
    suite: 'lib',
    path: 'js_interop/foo_test.dart',
  );
  final jsInteropArgs = compilerConfiguration.computeCompilerArguments(
    jsInteropTest,
    [],
    [jsInteropTest.path.toNativePath()],
  );
  Expect.isFalse(
    jsInteropArgs.contains('--deprecated-js-interop'),
    '$jsInteropArgs',
  );

  final optOutTest = createTestFile(
    source: '// ddcOptions=--no-deprecated-js-interop\n',
    suite: 'lib',
    path: 'js/opt_out_test.dart',
  );
  final optOutArgs = compilerConfiguration.computeCompilerArguments(
    optOutTest,
    [],
    [optOutTest.path.toNativePath()],
  );
  Expect.isFalse(optOutArgs.contains('--deprecated-js-interop'), '$optOutArgs');
  Expect.isTrue(
    optOutArgs.contains('--no-deprecated-js-interop'),
    '$optOutArgs',
  );
}

void testDeprecatedJsInteropNotInjectedForDart2wasm() {
  final configuration = makeConfiguration([
    '--compiler=dart2wasm',
    '--runtime=d8',
  ], 'lib');
  final compilerConfiguration = configuration.compilerConfiguration;
  final testFile = createTestFile(
    source: '',
    suite: 'lib',
    path: 'js/foo_test.dart',
  );
  final args = compilerConfiguration.computeCompilerArguments(testFile, [], [
    testFile.path.toNativePath(),
  ]);
  Expect.isFalse(args.contains('--deprecated-js-interop'), '$args');
}

void testFastaPrecompiledCfe() {
  final sep = Platform.pathSeparator;
  FastaCompilationCommand commandFor(List<String> extraOptions) {
    final config = makeConfiguration([
      '--compiler=fasta',
      '--runtime=none',
      ...extraOptions,
    ], 'language');
    final artifact = config.compilerConfiguration.computeCompilationArtifact(
      '/tmp/out',
      ['--enable-experiment=records', 'foo.dart'],
      {},
    );
    return artifact.commands.single as FastaCompilationCommand;
  }

  // Precompiled batch: uses dartaotruntime, omits VM experiment flags,
  // and keeps `dart` in reproductionCommand.
  final batch = commandFor(['--arch=x64', '--use-sdk', '--precompiled-cfe']);
  Expect.isTrue(
    batch.executable.endsWith('dart-sdk${sep}bin${sep}dartaotruntime'),
    batch.executable,
  );
  Expect.equals(1, batch.batchArguments.length);
  Expect.isTrue(
    batch.batchArguments.single.endsWith('gen${sep}cfe_batch.dart.snapshot'),
    '${batch.batchArguments}',
  );
  Expect.isTrue(
    batch.reproductionCommand.contains('dart-sdk${sep}bin${sep}dart '),
    batch.reproductionCommand,
  );

  // Fallbacks to JIT batch.dart (--no-batch and ia32).
  for (final options in [
    ['--arch=x64', '--use-sdk', '--precompiled-cfe', '--no-batch'],
    ['--arch=ia32', '--use-sdk', '--precompiled-cfe'],
  ]) {
    final jit = commandFor(options);
    Expect.isTrue(
      jit.executable.endsWith('dart-sdk${sep}bin${sep}dart'),
      jit.executable,
    );
    Expect.equals('--enable-experiment=records', jit.batchArguments.first);
    Expect.isTrue(
      jit.batchArguments.last.endsWith('batch.dart'),
      '${jit.batchArguments}',
    );
  }
}
