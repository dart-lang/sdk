// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// @dart=2.18

import 'dart:io';

import 'package:test/test.dart';

import '../utils.dart';
import 'helpers.dart';

String? get _sanitizerSkipReason {
  if (!Platform.isLinux) return 'Sanitizer runtimes are Linux-only.';
  return null;
}

void main([List<String> args = const []]) async {
  if (!nativeAssetsExperimentAvailableOnCurrentChannel) {
    return;
  }

  // No --source option, `dart run` from source does not output target program
  // stdout.

  for (final package in [
    'dev_dependency_with_hook',
    'native_add_version_skew',
    'native_add',
    'native_dynamic_linking',
    'system_library',
  ]) {
    for (final compiler in [
      null,
      if (package == 'dev_dependency_with_hook') 'cli',
    ]) {
      final compilerArgs = [
        if (compiler != null) ...['--compiler', compiler]
      ];
      final suffix = compiler != null ? ' --compiler $compiler' : '';
      test('package:$package dart test$suffix', timeout: longTimeout, () async {
        await nativeAssetsTest(package, usePubWorkspace: true,
            (packageUri) async {
          final result = await runDart(
            arguments: [
              'test',
              ...compilerArgs,
            ],
            workingDirectory: packageUri,
            logger: logger,
          );
          expect(result.stdout, contains('Running build hooks'));
          expect(result.stdout, isNot(contains('Running link hooks')));
          expect(
            result.stdout,
            stringContainsInOrder(
              [
                'All tests passed!',
              ],
            ),
          );
        });
      });
    }
  }

  test('dart test with a code asset whose header has no room for its path',
      timeout: longTimeout,
      skip: Platform.isMacOS ? false : 'Only macOS rewrites install names.',
      () async {
    await nativeAssetsTest('native_add', (packageUri) async {
      if (await linkNativeAddWithoutHeaderRoomOrSkip(packageUri)) {
        return;
      }
      final result = await runDart(
        arguments: ['test'],
        workingDirectory: packageUri,
        logger: logger,
      );
      expect(result.stdout, contains('+1: All tests passed!'));
      expect(result.stdout, isNot(contains('keeps its install name')));
      expect(
        result.stderr,
        contains(
          'Warning: Code asset "$nativeAddAssetId" keeps its install name '
          '"@rpath/m.dylib"',
        ),
      );
      expect(
        'keeps its install name'.allMatches(result.stderr),
        hasLength(1),
      );
    });
  });

  for (final compiler in ['kernel', 'cli']) {
    test('dart run test:test', timeout: longTimeout, () async {
      await nativeAssetsTest('native_add', (packageUri) async {
        final result = await runDart(
          arguments: [
            'run',
            'test:test',
            '--compiler',
            compiler,
          ],
          workingDirectory: packageUri,
          logger: logger,
        );
        expect(
          result.stdout,
          stringContainsInOrder(
            [
              'native add test',
              'All tests passed!',
            ],
          ),
        );
      });
    });
  }

  for (final sanitizer in ['asan', 'msan', 'tsan']) {
    test(
      'dart test -c cli -p vm-$sanitizer with native assets',
      timeout: longTimeout,
      skip: _sanitizerSkipReason,
      () async {
        await nativeAssetsTest('native_add', (packageUri) async {
          final result = await runDart(
            arguments: [
              'test',
              '-c',
              'cli',
              '-p',
              'vm-$sanitizer',
            ],
            workingDirectory: packageUri,
            logger: logger,
          );
          expect(result.stdout, contains('Running build hooks'));
          expect(
            result.stdout,
            stringContainsInOrder([
              'native add test',
              'All tests passed!',
            ]),
          );
        });
      },
    );
  }

  test(
    'dart test -c cli -p vm-asan reports native memory errors',
    timeout: longTimeout,
    skip: _sanitizerSkipReason,
    () async {
      await nativeAssetsTest('native_add', (packageUri) async {
        await copyTestData(
          sdkRootUri.resolve(
            'third_party/pkg/native/pkgs/hooks_runner/test_data/'
            'native_add_asan_error/',
          ),
          packageUri,
        );
        final result = await runDart(
          arguments: [
            'test',
            '-c',
            'cli',
            '-p',
            'vm-asan',
          ],
          workingDirectory: packageUri,
          logger: logger,
          expectExitCodeZero: false,
          environment: {
            'ASAN_OPTIONS': 'halt_on_error=1:exitcode=6:symbolize=1',
          },
        );
        expect(result.exitCode, isNot(0));
        expect(
          '${result.stdout}\n${result.stderr}',
          contains('ERROR: AddressSanitizer: heap-buffer-overflow'),
        );
      });
    },
  );

  test('run pub get if needed', timeout: longTimeout, () async {
    await nativeAssetsTest(
      'native_add',
      (dartAppUri) async {
        final result = await runDart(
          arguments: [
            'test',
          ],
          workingDirectory: dartAppUri,
          logger: logger,
        );
        expect(result.exitCode, equals(0));
      },
    );
  });

  test('with native dynamic linking', timeout: longTimeout, () async {
    await nativeAssetsTest('native_dynamic_linking', (packageUri) async {
      final result = await runDart(
        arguments: [
          'test',
        ],
        workingDirectory: packageUri,
        logger: logger,
      );
      expect(
        result.stdout,
        stringContainsInOrder(
          [
            'invoke native function',
            'All tests passed!',
          ],
        ),
      );
    });
  });

  for (final compiler in ['kernel', 'cli']) {
    for (final usePubWorkspace in [true, false]) {
      test(
        'dart test with user defines',
        timeout: longTimeout,
        () async {
          await nativeAssetsTest('user_defines',
              usePubWorkspace: usePubWorkspace, (packageUri) async {
            final result = await runDart(
              arguments: [
                'test',
                '--compiler',
                compiler,
              ],
              workingDirectory: packageUri,
              logger: logger,
            );
            expect(
              result.stdout,
              stringContainsInOrder(
                [
                  'All tests passed!',
                ],
              ),
            );
          });
        },
      );
    }
  }

  test('package:treeshaking_dylib_record_use dart test', timeout: longTimeout,
      () async {
    await nativeAssetsTest('treeshaking_dylib_record_use',
        usePubWorkspace: true, (packageUri) async {
      final result = await runDart(
        arguments: [
          '--enable-experiment=record-use',
          'test',
          '--compiler',
          'cli',
        ],
        workingDirectory: packageUri,
        logger: logger,
      );
      expect(result.stdout, contains('Running build hooks'));
      expect(
        result.stdout,
        anyOf(
          contains('All tests passed!'),
          // TODO(https://github.com/dart-lang/sdk/issues/63295): Use
          // DynamicLibrary.openAsset when available.
          contains('All tests skipped.'),
        ),
      );
    });
  });

  test(
    'updating native assets between runs takes effect rather than reusing stale pub snapshot',
    timeout: longTimeout,
    () async {
      await nativeAssetsTest('native_add', usePubWorkspace: true, (
        packageUri,
      ) async {
        final result1 = await runDart(
          arguments: ['test'],
          workingDirectory: packageUri,
          logger: logger,
        );
        expect(result1.stdout, contains('All tests passed!'));

        // Update the C code so add(a, b) returns a + b + 1.
        // The Dart test file is NOT modified, so its kernel is not recompiled
        // due to Dart source changes.
        final cFile = File.fromUri(packageUri.resolve('src/native_add.c'));
        final originalC = await cFile.readAsString();
        await cFile.writeAsString(
          originalC.replaceAll('return a + b;', 'return a + b + 1;'),
        );

        final result2 = await runDart(
          arguments: ['test'],
          workingDirectory: packageUri,
          logger: logger,
          expectExitCodeZero: false,
        );
        expect(result2.exitCode, isNot(0));
        expect(result2.stdout, contains('Expected: <10>'));
        expect(result2.stdout, contains('Actual: <11>'));
        expect(result2.stdout, contains('Some tests failed.'));
      });
    },
  );
}
