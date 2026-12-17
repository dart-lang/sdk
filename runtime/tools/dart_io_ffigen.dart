// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:ffigen/ffigen.dart';

Future<void> main() async {
  final repoRoot = Platform.script.resolve('../../');
  final outputUri = repoRoot.resolve(
    'sdk/lib/_internal/vm/bin/ffi_native_bindings.dart',
  );
  final generator = FfiGenerator(
    input: Input(
      entryPoints: [repoRoot.resolve('runtime/bin/dart_io_ffi.h')],
      include: (header) => header.path.endsWith('dart_io_ffi.h'),
      compilerOptions: ['-I${repoRoot.resolve('runtime').toFilePath()}'],
    ),
    output: Output(
      dart: DartOutput(path: outputUri),
      format: false,
      style: const NativeExternalBindings(),
      preamble: '''
// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regenerate with: dart runtime/tools/dart_io_ffigen.dart (requires libclang).

part of "common_patch.dart";
''',
    ),
    visitors: [
      Visitor(
        func: (node) {
          node.isIncluded = true;
          node.name = _toPrivateCamelCase(node.name);
        },
      ),
    ],
  );
  await generator.generate();

  // Post-process the generated file: FFIgen does not currently support
  // generating into part files, so strip `import 'dart:ffi' as ffi;`
  // (`common_patch.dart` already imports it) and format the resulting part
  // file below instead of using `format: true`.
  final file = File.fromUri(outputUri);
  final contents = file.readAsStringSync().replaceAll(
    "import 'dart:ffi' as ffi;\n",
    '',
  );
  file.writeAsStringSync(contents);

  final formatResult = Process.runSync(Platform.resolvedExecutable, [
    'format',
    file.path,
  ]);
  if (formatResult.exitCode != 0) {
    stderr.write(formatResult.stderr);
    exit(formatResult.exitCode);
  }
}

/// Converts a C symbol name from `runtime/bin/dart_io_ffi.h` to its private
/// Dart FFI binding name.
///
/// C symbols use `DartIo_<Class>_<Method>` (or `DartIo_<Function>` for
/// top-level helpers) so `extern "C"` names share a `DartIo_` namespace and
/// avoid collisions in the global C linker namespace.
///
/// Dart bindings strip the `DartIo_` prefix, convert the remaining segments to
/// `lowerCamelCase` (lowercasing leading acronyms as a unit), and prepend `_`
/// so the bindings stay library-private to `dart:io` and do not leak to
/// importers:
///
/// - `DartIo_File_ResolveSymbolicLinks` -> `_fileResolveSymbolicLinks`
/// - `DartIo_IOService_NewServicePort` -> `_ioServiceNewServicePort`
/// - `DartIo_OSError_inProgressErrorCode` -> `_osErrorInProgressErrorCode`
/// - `DartIo_X509_Der` -> `_x509Der`
/// - `DartIo_SystemEncodingToString` -> `_systemEncodingToString`
String _toPrivateCamelCase(String cName) {
  final stripped = cName.replaceFirst(RegExp(r'^DartIo_'), '');
  final parts = stripped.split('_');
  final first = parts.first.replaceFirstMapped(
    RegExp(r'^([A-Z]+)(?=[A-Z][a-z]|$)|^[A-Z]'),
    (m) => m[0]!.toLowerCase(),
  );
  final rest = parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1));
  return '_$first${rest.join()}';
}
