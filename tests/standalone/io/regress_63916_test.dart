// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Verify that on Windows paths on UNC shares (including mapped network drives)
// canonicalize to `\\server\share\...` rather than `\\?\UNC\server\share\...`,
// and that the `dart` CLI launcher works when invoked from a UNC path.
//
// Regression test for https://github.com/dart-lang/sdk/issues/63916.

import 'dart:io';

import 'package:expect/expect.dart';
import 'package:path/path.dart' as p;

final _uncRootPattern = RegExp(r'^\\\\[^\\?][^\\]*\\[^\\]+$');
final _extendedUncRootPattern = RegExp(
  r'^\\\\\?\\UNC\\[^\\]+\\[^\\]+$',
  caseSensitive: false,
);

// Convert `C:\x\y\z` to `\\localhost\C$\x\y\z`, leaving UNC paths unchanged.
String toUnc(String path) {
  if (path.startsWith(r'\\')) return path;
  Expect.isTrue(RegExp(r'^[a-zA-Z]:\\').hasMatch(path), path);
  return r'\\localhost\' + path[0] + r'$' + path.substring(2);
}

// Check that [actual] is a valid UNC path starting with [prefix] which refers
// to [canonicalTarget] (a canonical `X:\...` or `\\server\share\...` path).
void expectUncPathTo(
  String canonicalTarget,
  String actual, {
  String prefix = r'\\',
}) {
  Expect.isTrue(actual.startsWith(prefix), actual);
  final relativeTarget = canonicalTarget.startsWith(r'\\')
      ? canonicalTarget.substring(p.rootPrefix(canonicalTarget).length)
      : canonicalTarget.substring(2);
  // Server and share names may come back with a different case.
  Expect.isTrue(
    actual.toLowerCase().endsWith(relativeTarget.toLowerCase()),
    '$actual does not refer to $canonicalTarget',
  );
  final shareRoot = actual.substring(0, actual.length - relativeTarget.length);
  final rootPattern = prefix == r'\\?\UNC\'
      ? _extendedUncRootPattern
      : _uncRootPattern;
  Expect.isTrue(
    rootPattern.hasMatch(shareRoot),
    'Unexpected UNC share root "$shareRoot" in "$actual"',
  );
  Expect.isTrue(FileSystemEntity.typeSync(actual) != .notFound, actual);
}

Future<void> testResolveSymbolicLinks(Directory temp) async {
  final file = File(p.join(temp.path, 'file.txt'))..writeAsStringSync('x');
  final dir = Directory(p.join(temp.path, 'dir'))..createSync();

  // Canonicalize the local paths first to expand any 8.3 short names.
  final localFile = file.resolveSymbolicLinksSync();
  final localDir = dir.resolveSymbolicLinksSync();

  final uncFile = File(toUnc(file.path));
  final uncDir = Directory(toUnc(dir.path));
  expectUncPathTo(localFile, uncFile.resolveSymbolicLinksSync());
  expectUncPathTo(localFile, await uncFile.resolveSymbolicLinks());
  expectUncPathTo(localDir, uncDir.resolveSymbolicLinksSync());
  expectUncPathTo(localDir, await uncDir.resolveSymbolicLinks());

  final dotDotUncFile = File(p.join(uncDir.path, '..', 'file.txt'));
  expectUncPathTo(localFile, dotDotUncFile.resolveSymbolicLinksSync());

  // An explicit `\\?\UNC\` prefix in the input is preserved.
  final prefixedFile = File(r'\\?\UNC\' + uncFile.path.substring(2));
  expectUncPathTo(
    localFile,
    prefixedFile.resolveSymbolicLinksSync(),
    prefix: r'\\?\UNC\',
  );
}

Future<void> runUncDart(
  String dart,
  List<String> args, {
  required String expectedDart,
  required String expectedScript,
}) async {
  final result = await Process.run(toUnc(dart), args);
  Expect.equals(
    0,
    result.exitCode,
    'args: $args\nstdout:\n${result.stdout}\nstderr:\n${result.stderr}',
  );
  final lines = (result.stdout as String).trim().split(RegExp(r'\r?\n'));
  Expect.equals(2, lines.length, 'stdout:\n${result.stdout}');
  expectUncPathTo(expectedDart, lines[0]);
  expectUncPathTo(expectedScript, lines[1]);
}

// Run the `dart` launcher (both directly and through `dartdev`) and a script
// from UNC paths, as happens when the SDK is on a mapped network drive.
Future<void> testLauncherFromUncPath(Directory temp) async {
  final binDir = p.dirname(Platform.resolvedExecutable);
  final dart = p.join(binDir, 'dart.exe');
  final dartVm = p.join(binDir, 'dartvm.exe');
  if (!p.equals(Platform.resolvedExecutable, dart) ||
      !File(dartVm).existsSync()) {
    print('Not running from the dart launcher, skipping launcher test.');
    return;
  }

  final script = File(p.join(temp.path, 'script.dart'))
    ..writeAsStringSync('''
import 'dart:io';

void main() {
  print(Platform.resolvedExecutable);
  print(Platform.script.toFilePath());
}
''');
  final canonicalDart = File(dart).resolveSymbolicLinksSync();
  final canonicalScript = script.resolveSymbolicLinksSync();
  final uncScript = toUnc(canonicalScript);

  // Exercises `DartDev::InvokeDartVM` (`skip_dartdev == true`).
  await runUncDart(
    dart,
    [uncScript],
    expectedDart: canonicalDart,
    expectedScript: canonicalScript,
  );

  final hasDartDevSnapshot =
      File(p.join(binDir, 'snapshots', 'dartdev_aot.dart.snapshot'))
          .existsSync() ||
      File(p.join(binDir, 'dartdev_aot.dart.snapshot')).existsSync();
  if (hasDartDevSnapshot) {
    // Exercises `Snapshot::TryReadSDKSnapshot`, `DartDev::RunDartDev`, and
    // `DartDev::RunExecResultCallback` (`skip_dartdev == false`).
    await runUncDart(
      dart,
      ['run', uncScript],
      expectedDart: canonicalDart,
      expectedScript: canonicalScript,
    );
  }
}

void main() async {
  // This is Windows only test.
  if (!Platform.isWindows) {
    return;
  }

  final temp = Directory.systemTemp.createTempSync('regress_63916');
  try {
    await testResolveSymbolicLinks(temp);
    await testLauncherFromUncPath(temp);
  } finally {
    temp.deleteSync(recursive: true);
  }
}
