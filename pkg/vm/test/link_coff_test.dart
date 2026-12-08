// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';

import 'package:expect/expect.dart';

Future<void> main() async {
  final script = Platform.script.resolve('../tool/link_coff.dart').toFilePath();
  final dir = Directory.systemTemp.createTempSync('link_coff_test');
  try {
    final fakeLinker = File('${dir.path}${Platform.pathSeparator}linker.dart')
      ..writeAsStringSync(r'''
import 'dart:io';

void main(List<String> args) {
  final mode = Platform.environment['FAKE_LINKER_MODE'] ?? 'pass';
  final envCheck = Platform.environment['FAKE_LINKER_ENV'] ?? '';
  final outIndex = args.indexOf('-o');
  final output = args[outIndex + 1];
  final input = args.last;
  final flags = args.sublist(0, outIndex).join(',');
  if (mode == 'crash_second' && output.endsWith('-2.part.so')) {
    stderr.writeln('simulated crash on $input');
    exit(Platform.isWindows ? 3 : 253);
  }
  File(output).writeAsStringSync('$envCheck|$flags|$input');
}
''');

    final unit1Obj = '${dir.path}${Platform.pathSeparator}out.obj';
    final unit2Obj = '${dir.path}${Platform.pathSeparator}out.obj-2.part.obj';
    final unit3Obj = '${dir.path}${Platform.pathSeparator}out.obj-3.part.obj';
    final manifest = '${dir.path}${Platform.pathSeparator}loading_units.json';
    File(manifest).writeAsStringSync(
      jsonEncode({
        'loadingUnits': [
          {'id': 1, 'path': unit1Obj},
          {'id': 2, 'path': unit2Obj},
          {'id': 3, 'path': unit3Obj},
        ],
      }),
    );

    Future<ProcessResult> runScript(
      List<String> args, {
      Map<String, String>? environment,
    }) => Process.run(Platform.resolvedExecutable, [
      script,
      ...args,
    ], environment: environment);

    // 1. Multi-unit manifest links each unit and forwards linker flags and env.
    final passDir = Directory('${dir.path}${Platform.pathSeparator}pass')
      ..createSync();
    final passDll = '${passDir.path}${Platform.pathSeparator}out.dll';
    final passUnit2Dll = '$passDll-2.part.so';
    final passUnit3Dll = '$passDll-3.part.so';
    final passResult = await runScript(
      [
        '--linker=${Platform.resolvedExecutable}',
        '--manifest=$manifest',
        '--output=$passDll',
        '--',
        fakeLinker.path,
        '--flag-a',
      ],
      environment: {'FAKE_LINKER_ENV': 'ok'},
    );
    Expect.equals(0, passResult.exitCode, passResult.stderr as String);
    Expect.equals('ok|--flag-a|$unit1Obj', File(passDll).readAsStringSync());
    Expect.equals(
      'ok|--flag-a|$unit2Obj',
      File(passUnit2Dll).readAsStringSync(),
    );
    Expect.equals(
      'ok|--flag-a|$unit3Obj',
      File(passUnit3Dll).readAsStringSync(),
    );

    // 2. Single --input object links directly into --output.
    final singleDll = '${dir.path}${Platform.pathSeparator}single.dll';
    final singleResult = await runScript([
      '--linker=${Platform.resolvedExecutable}',
      '--input=$unit1Obj',
      '--output=$singleDll',
      '--',
      fakeLinker.path,
    ]);
    Expect.equals(0, singleResult.exitCode, singleResult.stderr as String);
    Expect.equals('||$unit1Obj', File(singleDll).readAsStringSync());

    // 3. Positional input and -o short flag.
    final positionalDll = '${dir.path}${Platform.pathSeparator}positional.dll';
    final positionalResult = await runScript([
      '--linker',
      Platform.resolvedExecutable,
      '-o',
      positionalDll,
      unit1Obj,
      '--',
      fakeLinker.path,
    ]);
    Expect.equals(
      0,
      positionalResult.exitCode,
      positionalResult.stderr as String,
    );
    Expect.equals('||$unit1Obj', File(positionalDll).readAsStringSync());

    // 4. --help exits 0 and documents -o/--output.
    final helpResult = await runScript(['--help']);
    Expect.equals(0, helpResult.exitCode);
    Expect.isTrue((helpResult.stdout as String).contains('-o, --output='));

    // 5. Linker crash propagates its exact exit code and stderr, and stops.
    final crashDir = Directory('${dir.path}${Platform.pathSeparator}crash')
      ..createSync();
    final crashDll = '${crashDir.path}${Platform.pathSeparator}out.dll';
    final crashUnit2Dll = '$crashDll-2.part.so';
    final crashUnit3Dll = '$crashDll-3.part.so';
    final crashResult = await runScript(
      [
        '--linker=${Platform.resolvedExecutable}',
        '--manifest=$manifest',
        '--output=$crashDll',
        '--',
        fakeLinker.path,
      ],
      environment: {'FAKE_LINKER_MODE': 'crash_second'},
    );
    Expect.equals(Platform.isWindows ? 3 : 253, crashResult.exitCode);
    Expect.isTrue(File(crashDll).existsSync());
    Expect.isFalse(File(crashUnit2Dll).existsSync());
    Expect.isFalse(File(crashUnit3Dll).existsSync());
    Expect.isTrue(
      (crashResult.stderr as String).contains('simulated crash on $unit2Obj'),
    );

    // 6. Manifest errors: empty, missing, missing root unit, duplicate/bad id.
    Future<void> expectManifestError(
      String name,
      Object content,
      String expectedMessage,
    ) async {
      final path = '${dir.path}${Platform.pathSeparator}$name.json';
      File(path).writeAsStringSync(jsonEncode(content));
      final res = await runScript([
        '--linker=${Platform.resolvedExecutable}',
        '--manifest=$path',
        '--output=${dir.path}${Platform.pathSeparator}$name.dll',
        '--',
        fakeLinker.path,
      ]);
      Expect.notEquals(0, res.exitCode);
      Expect.isTrue(
        (res.stderr as String).contains(expectedMessage),
        'Expected "$expectedMessage" in stderr: ${res.stderr}',
      );
    }

    await expectManifestError('empty', {
      'loadingUnits': [],
    }, 'No loading units found');
    await expectManifestError('no_root', {
      'loadingUnits': [
        {'id': 2, 'path': unit2Obj},
      ],
    }, 'missing root loading unit 1');
    await expectManifestError('dup_id', {
      'loadingUnits': [
        {'id': 1, 'path': unit1Obj},
        {'id': 1, 'path': unit2Obj},
      ],
    }, 'Duplicate loading unit id 1');
    await expectManifestError('bad_id', {
      'loadingUnits': [
        {'id': 0, 'path': unit1Obj},
      ],
    }, 'Invalid loading unit id 0');
    await expectManifestError('empty_path', {
      'loadingUnits': [
        {'id': 1, 'path': ''},
      ],
    }, 'Empty object path');

    final missingResult = await runScript([
      '--linker=${Platform.resolvedExecutable}',
      '--manifest=${dir.path}${Platform.pathSeparator}does_not_exist.json',
      '--output=${dir.path}${Platform.pathSeparator}missing.dll',
      '--',
      fakeLinker.path,
    ]);
    Expect.notEquals(0, missingResult.exitCode);
    Expect.isTrue(
      (missingResult.stderr as String).contains(
        'Failed to read loading unit manifest',
      ),
    );

    // 7. Argument validation and missing linker executable errors.
    Future<void> expectArgError(List<String> args, String expected) async {
      final res = await runScript(args);
      Expect.notEquals(0, res.exitCode);
      Expect.isTrue(
        (res.stderr as String).contains(expected),
        'Expected "$expected" for $args, got: ${res.stderr}',
      );
    }

    await expectArgError(['--input=$unit1Obj'], 'Missing required option');
    await expectArgError([
      '--manifest=$manifest',
      '--input=$unit1Obj',
      '-o',
      singleDll,
    ], 'Specify exactly one');
    await expectArgError(['--output', '--', '-shared'], 'Missing value for');
    await expectArgError([
      '--manifest=',
      unit1Obj,
      '-o',
      singleDll,
    ], 'Empty value for --manifest');
    await expectArgError([
      '--linker=',
      unit1Obj,
      '-o',
      singleDll,
    ], 'Empty value for --linker');
    await expectArgError([
      unit1Obj,
      '--input=$unit2Obj',
      '-o',
      singleDll,
    ], 'Duplicate input');
    await expectArgError([
      '--input=$unit2Obj',
      unit1Obj,
      '-o',
      singleDll,
    ], 'Duplicate input');
    await expectArgError(['--unknown', unit1Obj, '-o', singleDll], 'Unknown');

    final missingLinkerResult = await runScript([
      '--linker=${dir.path}${Platform.pathSeparator}no_such_linker',
      '--input=$unit1Obj',
      '--output=${dir.path}${Platform.pathSeparator}no_linker.dll',
    ]);
    Expect.notEquals(0, missingLinkerResult.exitCode);
    Expect.isTrue(
      (missingLinkerResult.stderr as String).contains('Failed to start linker'),
    );
  } finally {
    dir.deleteSync(recursive: true);
  }
}
