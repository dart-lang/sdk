// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// Links PE/COFF object file(s) produced by `gen_snapshot` into DLL(s).
///
/// When `--manifest` is given, links each loading unit listed in the manifest:
/// unit 1 into `<output>`, and unit N into `<output>-N.part.so` (matching what
/// the standalone embedder's `Loader::DeferredLoadHandler` loads).
///
/// When `--input` (or a positional object path) is given instead, links that
/// single PE/COFF object into `<output>`.
library;

import 'dart:convert';
import 'dart:io';

const _defaultLinkerArgs = <String>[
  '--target=x86_64-windows',
  '-nostdlib',
  '-Wl,/NOENTRY',
  '-Wl,/DEBUG',
  '-shared',
];

const _usage = '''
Usage: dart pkg/vm/tool/link_coff.dart [options] [input.obj] [-- <linker-args>...]

Links PE/COFF object file(s) emitted by gen_snapshot into DLL(s).

Options:
  --manifest=<path>      Loading unit manifest written by gen_snapshot.
  --input=<path>         Single PE/COFF object to link (alternative to --manifest).
  -o, --output=<path>    Output DLL path for the root loading unit (required).
  --linker=<path>        Linker executable (default: buildtools/win-x64/clang/bin/clang.exe).
  -h, --help             Show this usage message.

If `-- <linker-args>...` is omitted (or empty), defaults to:
  --target=x86_64-windows -nostdlib -Wl,/NOENTRY -Wl,/DEBUG -shared
''';

String _defaultLinker() {
  final scriptPath = File.fromUri(Platform.script).resolveSymbolicLinksSync();
  return Uri.file(
    scriptPath,
  ).resolve('../../../buildtools/win-x64/clang/bin/clang.exe').toFilePath();
}

Future<Never> _fail(String message, {bool showUsage = false}) async {
  stderr.writeln(message);
  if (showUsage) {
    stderr.write(_usage);
  }
  await stderr.flush();
  exit(1);
}

Future<void> main(List<String> args) async {
  String? manifestPath;
  String? inputPath;
  String? outputPath;
  String? linkerPath;
  List<String>? linkerArgs;

  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    if (arg == '--') {
      if (i + 1 < args.length) {
        linkerArgs = args.sublist(i + 1);
      }
      break;
    }
    if (arg == '-h' || arg == '--help') {
      stdout.write(_usage);
      return;
    }

    Future<String> takeValue(String option) async {
      final eq = arg.indexOf('=');
      if (eq != -1) {
        final value = arg.substring(eq + 1);
        if (value.isEmpty) {
          await _fail('Empty value for $option.', showUsage: true);
        }
        return value;
      }
      if (i + 1 >= args.length ||
          args[i + 1].isEmpty ||
          args[i + 1].startsWith('-')) {
        await _fail('Missing value for $option.', showUsage: true);
      }
      return args[++i];
    }

    if (arg == '--manifest' || arg.startsWith('--manifest=')) {
      if (manifestPath != null) {
        await _fail('Duplicate option: --manifest.', showUsage: true);
      }
      manifestPath = await takeValue('--manifest');
    } else if (arg == '--input' || arg.startsWith('--input=')) {
      if (inputPath != null) {
        await _fail('Duplicate input: $arg.', showUsage: true);
      }
      inputPath = await takeValue('--input');
    } else if (arg == '--output' ||
        arg.startsWith('--output=') ||
        arg == '-o') {
      if (outputPath != null) {
        await _fail('Duplicate option: --output.', showUsage: true);
      }
      outputPath = await takeValue(arg == '-o' ? '-o' : '--output');
    } else if (arg == '--linker' || arg.startsWith('--linker=')) {
      if (linkerPath != null) {
        await _fail('Duplicate option: --linker.', showUsage: true);
      }
      linkerPath = await takeValue('--linker');
    } else if (arg.startsWith('-')) {
      await _fail('Unknown option: $arg', showUsage: true);
    } else if (inputPath == null) {
      if (arg.isEmpty) {
        await _fail('Empty input path.', showUsage: true);
      }
      inputPath = arg;
    } else {
      await _fail('Duplicate input: $arg.', showUsage: true);
    }
  }

  if (outputPath == null) {
    await _fail('Missing required option: --output.', showUsage: true);
  }
  if ((manifestPath != null) == (inputPath != null)) {
    await _fail(
      'Specify exactly one of --manifest or --input.',
      showUsage: true,
    );
  }

  final List<({int id, String path})> units;
  if (manifestPath != null) {
    try {
      final contents = File(manifestPath).readAsStringSync();
      final decoded = jsonDecode(contents) as Map<String, dynamic>;
      final rawUnits = decoded['loadingUnits'] as List<dynamic>;
      units = [
        for (final unit in rawUnits.cast<Map<String, dynamic>>())
          (id: unit['id'] as int, path: unit['path'] as String),
      ];
    } catch (e) {
      await _fail('Failed to read loading unit manifest "$manifestPath": $e');
    }
    if (units.isEmpty) {
      await _fail('No loading units found in "$manifestPath".');
    }
    final seenIds = <int>{};
    for (final unit in units) {
      if (unit.id < 1) {
        await _fail(
          'Invalid loading unit id ${unit.id} in "$manifestPath" '
          '(expected >= 1).',
        );
      }
      if (!seenIds.add(unit.id)) {
        await _fail('Duplicate loading unit id ${unit.id} in "$manifestPath".');
      }
      if (unit.path.isEmpty) {
        await _fail(
          'Empty object path for loading unit ${unit.id} in "$manifestPath".',
        );
      }
    }
    if (!seenIds.contains(1)) {
      await _fail(
        'Loading unit manifest "$manifestPath" is missing root loading unit 1.',
      );
    }
  } else {
    units = [(id: 1, path: inputPath!)];
  }

  final linker = linkerPath ?? _defaultLinker();
  final effectiveLinkerArgs = linkerArgs ?? _defaultLinkerArgs;

  for (final unit in units) {
    final unitOutput = unit.id == 1
        ? outputPath
        : '$outputPath-${unit.id}.part.so';
    final commandArgs = [...effectiveLinkerArgs, '-o', unitOutput, unit.path];
    final Process process;
    try {
      process = await Process.start(
        linker,
        commandArgs,
        mode: ProcessStartMode.inheritStdio,
      );
    } on ProcessException catch (e) {
      await _fail('Failed to start linker "$linker": $e');
    }
    final code = await process.exitCode;
    if (code != 0) {
      if (!Platform.isWindows && code < 0) {
        exit(128 - code);
      }
      exit(code);
    }
  }
}
