// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

@TestOn('mac-os')
library;

import 'dart:io';

import 'package:cli_util/cli_logging.dart';
import 'package:dartdev/src/core.dart';
import 'package:dartdev/src/native_assets_bundling.dart'
    show libOutputDirectoryUri;
import 'package:dartdev/src/native_assets_macos.dart';
import 'package:dartdev/src/progress.dart';
import 'package:dartdev/src/utils.dart' show minimumSupportedMacOSVersion;
import 'package:test/test.dart';

import 'helpers.dart';

const loadCommandsDoNotFit = 'larger updated load commands do not fit';

const alsoAfterKeeping = 'also after keeping its install name';

/// A long name, so that the paths in the tests are much longer than the
/// install names they replace.
final longName = 'long' * 25;

void main() {
  late Directory tempDir;
  late Directory libDir;

  setUp(() async {
    final rawTempDir = await Directory.systemTemp.createTemp(
      'dartdev_install_names_',
    );
    tempDir = Directory(await rawTempDir.resolveSymbolicLinks());
    libDir = await Directory('${tempDir.path}/$longName').create();
  });

  tearDown(() async {
    if ((Platform.environment[keepTempKey] ?? '').isEmpty) {
      await tempDir.delete(recursive: true);
    }
  });

  String lib(String fileName) => '${libDir.path}/$fileName';

  /// Links [fileNameB] with the install name [installNameB] and, if [withA]
  /// is true, `liba.dylib`, which links against it, into [libDir].
  ///
  /// If [padA] or [padB] is false, that dylib is linked without
  /// `-headerpad_max_install_names`, so that its header may have no room for a
  /// longer install name. Each test checks that with [skipIfHeaderHasRoom].
  Future<void> linkDylibs({
    bool withA = true,
    bool padA = true,
    bool padB = true,
    String fileNameB = 'libb.dylib',
    String installNameB = '@rpath/libb.dylib',
  }) async {
    final bSource = File('${tempDir.path}/b.c')
      ..writeAsStringSync('''
static int counter = 0;
int b_value(void) { return 21; }
int b_count(void) { return ++counter; }
''');
    final aSource = File('${tempDir.path}/a.c')
      ..writeAsStringSync('''
int b_value(void);
int b_count(void);
int a_value(void) { return b_value() * 2; }
int a_count_through_b(void) { return b_count(); }
''');
    Future<void> link(
      String fileName,
      String installName,
      bool pad,
      List<String> inputs,
    ) => _run('xcrun', [
      'clang',
      '-arch',
      clangArch,
      '-mmacos-version-min=$minimumSupportedMacOSVersion',
      '-dynamiclib',
      if (pad) '-Wl,-headerpad_max_install_names',
      '-install_name',
      installName,
      '-o',
      lib(fileName),
      ...inputs,
    ]);
    await link(fileNameB, installNameB, padB, [bSource.path]);
    if (withA) {
      await link('liba.dylib', '@rpath/liba.dylib', padA, [
        lib(fileNameB),
        aSource.path,
      ]);
    }
  }

  /// The code assets `package:repro/<file name>` for [fileNames] in
  /// [directory].
  List<CodeAssetDylib> assets(
    String directory, [
    List<String> fileNames = const ['liba.dylib', 'libb.dylib'],
  ]) => [
    for (final fileName in fileNames)
      (
        assetId: 'package:repro/$fileName',
        dylib: Uri.file('$directory/$fileName'),
      ),
  ];

  /// Runs [rewriteInstallNames] and returns what it printed to stderr. It
  /// prints nothing to stdout.
  Future<String> rewrite(
    List<CodeAssetDylib> dylibs, {
    bool relocatable = false,
  }) async {
    final logger = _RecordingLogger();
    await withDartdevLogger(
      () => rewriteInstallNames(dylibs, relocatable: relocatable),
      delegate: logger,
      output: ProgressOutput.stdout,
    );
    expect(logger.stdoutBuffer.toString(), isEmpty);
    return logger.stderrBuffer.toString();
  }

  String warning(String fileName, String installName) =>
      'Warning: Code asset "package:repro/$fileName" keeps its install name '
      '"$installName", because the header of $fileName has no room for its '
      'new install name and dependency paths. The asset still loads. Linking '
      'the dylib with -headerpad_max_install_names avoids this.\n';

  Matcher throwsWithMessage(Matcher message) => throwsA(
    isA<Exception>().having((e) => e.toString(), 'message', message),
  );

  final failsWithoutKeeping = throwsWithMessage(
    allOf(contains(loadCommandsDoNotFit), isNot(contains(alsoAfterKeeping))),
  );

  // Any install name is kept: an `@rpath/` one, as most prebuilt dylibs have,
  // and an absolute one, as from the machine that built the dylib.
  for (final installNameB in [
    '@rpath/libb.dylib',
    '/usr/local/lib/libb.dylib',
  ]) {
    test(
      'keeps the install name "$installNameB" of a dylib without room',
      () async {
        await linkDylibs(padB: false, installNameB: installNameB);
        if (await skipIfHeaderHasRoom(lib('libb.dylib'), [
          '-id',
          lib('libb.dylib'),
        ])) {
          return;
        }

        expect(
          await rewrite(assets(libDir.path)),
          warning('libb.dylib', installNameB),
        );
        expect(await _installName(lib('libb.dylib')), installNameB);
        expect(await _dependencies(lib('liba.dylib')), [
          lib('libb.dylib'),
          '/usr/lib/libSystem.B.dylib',
        ]);
      },
    );
  }

  test('keeps the install name of a dylib without room and changes its '
      'dependencies', () async {
    // liba.dylib references libb.dylib by a path longer than its new one, so
    // only the new install name of liba.dylib does not fit.
    final installNameB = '${libDir.path}_build/libb.dylib';
    await linkDylibs(padA: false, installNameB: installNameB);
    // Signed with codesign, as a prebuilt is, so that install_name_tool leaves
    // the signature invalid and codesign --verify checks that dartdev signs it
    // again.
    await _run('codesign', ['--force', '--sign', '-', lib('liba.dylib')]);
    if (await skipIfHeaderHasRoom(lib('liba.dylib'), [
      '-id',
      lib('liba.dylib'),
      '-change',
      installNameB,
      lib('libb.dylib'),
    ])) {
      return;
    }

    expect(
      await rewrite(assets(libDir.path)),
      warning('liba.dylib', '@rpath/liba.dylib'),
    );
    expect(await _installName(lib('liba.dylib')), '@rpath/liba.dylib');
    expect(await _dependencies(lib('liba.dylib')), [
      lib('libb.dylib'),
      '/usr/lib/libSystem.B.dylib',
    ]);
    await _run('codesign', ['--verify', lib('liba.dylib')]);

    // `42 1 2 3`: liba.dylib calls into libb.dylib, and both count on one
    // counter, so the process has one image of libb.dylib. Nothing is at the
    // old path of libb.dylib. One process per load order.
    final script = File('${tempDir.path}/load.dart')
      ..writeAsStringSync(r"""
import 'dart:ffi';

void main(List<String> args) {
  final [directory, ...fileNames] = args;
  final libraries = {
    for (final name in fileNames) name: DynamicLibrary.open('$directory/$name'),
  };
  int call(String library, String symbol) => libraries[library]!
      .lookupFunction<Int32 Function(), int Function()>(symbol)();
  print([
    call('liba.dylib', 'a_value'),
    call('liba.dylib', 'a_count_through_b'),
    call('libb.dylib', 'b_count'),
    call('liba.dylib', 'a_count_through_b'),
  ].join(' '));
}
""");
    for (final order in [
      ['liba.dylib', 'libb.dylib'],
      ['libb.dylib', 'liba.dylib'],
    ]) {
      final output = await _run(Platform.resolvedExecutable, [
        script.path,
        libDir.path,
        ...order,
      ]);
      expect(output.trim(), '42 1 2 3');
    }
  });

  test('fails for a dylib without room when its dependencies do not fit '
      'either', () async {
    const installNameB = '@rpath/libb.dylib';
    await linkDylibs(padA: false, padB: false, installNameB: installNameB);
    if (await skipIfHeaderHasRoom(lib('liba.dylib'), [
      '-change',
      installNameB,
      lib('libb.dylib'),
    ])) {
      return;
    }

    await expectLater(
      rewrite(assets(libDir.path)),
      throwsWithMessage(
        allOf(
          contains('liba.dylib, $alsoAfterKeeping:\n'),
          contains('After keeping the install name:\n'),
        ),
      ),
    );
  });

  test('fails for a dylib without room in dart build cli', () async {
    // `@rpath/lib/<file name>` must not fit either.
    final fileNameB = '$longName.dylib';
    await linkDylibs(withA: false, padB: false, fileNameB: fileNameB);
    if (await skipIfHeaderHasRoom(lib(fileNameB), [
      '-id',
      Uri.file(
        '@rpath/',
      ).resolveUri(libOutputDirectoryUri).resolve(fileNameB).toFilePath(),
    ])) {
      return;
    }

    await expectLater(
      rewrite(assets(libDir.path, [fileNameB]), relocatable: true),
      failsWithoutKeeping,
    );
  });

  test('fails for a dylib without room in a directory reached through a '
      'symlink', () async {
    await linkDylibs(withA: false, padB: false);
    final linkDir = Link('${tempDir.path}/link_$longName')
      ..createSync(libDir.path);
    if (await skipIfHeaderHasRoom(lib('libb.dylib'), [
      '-id',
      '${linkDir.path}/libb.dylib',
    ])) {
      return;
    }

    await expectLater(
      rewrite(assets(linkDir.path, ['libb.dylib'])),
      failsWithoutKeeping,
    );
  });

  test('fails on other install_name_tool errors', () async {
    await linkDylibs(withA: false);
    // install_name_tool refuses a dylib with bytes after its last segment.
    File(lib('libb.dylib')).writeAsBytesSync([0], mode: FileMode.append);

    await expectLater(
      rewrite(assets(libDir.path, ['libb.dylib'])),
      throwsWithMessage(
        allOf(
          contains('Failed to set install names for dylib'),
          isNot(contains(loadCommandsDoNotFit)),
          isNot(contains(alsoAfterKeeping)),
        ),
      ),
    );
  });
}

Future<String> _run(String executable, List<String> arguments) async {
  final result = await Process.run(executable, arguments);
  if (result.exitCode != 0) {
    throw Exception(
      '$executable ${arguments.join(' ')} failed:\n'
      '${result.stdout}${result.stderr}',
    );
  }
  return result.stdout as String;
}

Future<String> _installName(String dylib) async =>
    (await _run('otool', ['-D', dylib])).trim().split('\n').last.trim();

/// The install names of the dylibs [dylib] depends on.
///
/// `otool -L` prints the file name and the install name of the dylib itself
/// before its dependencies.
Future<List<String>> _dependencies(String dylib) async => [
  for (final line in (await _run('otool', [
    '-L',
    dylib,
  ])).trim().split('\n').skip(2))
    line.trim().split(' (compatibility').first,
];

/// A [Logger] that records what is printed to stdout and stderr.
final class _RecordingLogger implements Logger {
  final stdoutBuffer = StringBuffer();
  final stderrBuffer = StringBuffer();

  @override
  void stdout(String message) => stdoutBuffer.writeln(message);

  @override
  void stderr(String message) => stderrBuffer.writeln(message);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
