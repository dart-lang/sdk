// Copyright (c) 2025, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dartdev/src/commands/installed.dart';
import 'package:meta/meta.dart';
import 'package:pub_formats/pub_formats.dart';
import 'package:test/test.dart';
import 'package:yaml_edit/yaml_edit.dart';

import '../utils.dart';
import 'helpers.dart';

/// A package in the Dart SDK that we use for testing.
///
/// This package is on pub.dev, and on a Git repo, and on disk. So, this can be
/// used for testing hosted, git, and path installs.
///
/// Moreover it has an executables section in the pubspec.
const _packageForTest = 'vm_snapshot_analysis';

/// A valid version for [_packageForTest].
///
/// Not the newest version.
const _packageVersion = '0.7.5';

/// The name of an executable in [_packageForTest].
const _cliToolForTest = 'snapshot_analysis';

final _pathEnvVarSeparator = Platform.isWindows ? ';' : ':';

/// A package not in the Dart SDK repo. The Dart SDK repo takes too long to
/// clone.
const _gitPackageForTest = 'dart_app';

const String _dartDirectoryEnvKey = 'DART_DATA_HOME';

final _dartDevEntryScriptUri = resolveDartDevUri('bin/dartdev.dart');

final _sdkUri = resolveDartDevUri('.').resolve('../../');

final _packageRelativePath = Uri.directory('pkg/vm_snapshot_analysis/');

final _packageDir = Directory.fromUri(_sdkUri.resolveUri(_packageRelativePath));

/// Standalone, with its own pubspec.
final _package2RelativePath = Uri.directory('pkg/dartdev/test/data/dart_app/');

final _package2Dir = Directory.fromUri(
  _sdkUri.resolveUri(_package2RelativePath),
);

final _installPathResolutionDir = Directory.fromUri(
  _sdkUri.resolve('pkg/dartdev/test/data/install_path_resolution/'),
);

void main([List<String> args = const []]) async {
  if (!nativeAssetsExperimentAvailableOnCurrentChannel) {
    return;
  }

  final bool fromDartdevSource = args.contains('--source');
  final errorExitCode = fromDartdevSource
      ? /* Dartdev doesn't exit the process, it sends a message to the VM.*/ 0
      : 255;
  final argsFiltered = args.where((e) => e != '--source').toList();
  final testName = argsFiltered.isEmpty ? null : argsFiltered.join(' ');

  @isTest
  void skippableTest(
    String description,
    dynamic Function() body, {
    Timeout? timeout,
  }) {
    test(
      description,
      skip: !(testName == null || description.contains(testName)),
      timeout: timeout,
      body,
    );
  }

  final commandsHelpmessages = [
    (
      'install',
      '''
Install or upgrade a Dart CLI tool for global use.

Install all executables specified in a package's pubspec.yaml executables
section (https://dart.dev/tools/pub/pubspec#executables) on the PATH.

If the same package has been previously installed, it will be overwritten.

You can specify a package to install from pub.dev, a git repository, or a
local path using the `<package>[@<descriptor>]` syntax.

The `@<descriptor>` can be a version constraint (for hosted packages) or a
pub descriptor (consistent with pubspec.yaml).

Examples:
  dart install <pkg>
  dart install <pkg>@^3.0.0
  dart install '<pkg>@{hosted: https://pub.dev, version: ^3.0.0}'
  dart install '<pkg>@{git: {url: https://github.com/<owner>/<repo>, path: <path>}}'
  dart install '<pkg>@{path: /path/to/<pkg>}'

See https://dart.dev/to/package-descriptors for more details.

Usage: dart install <package>[@<descriptor>]
-h, --help         Print this usage information.
    --overwrite    Overwrite executables from other packages with the same name.

Run "dart help" to see global options.''',
    ),
    (
      'installed',
      '''
List globally installed Dart CLI tools.

Usage: dart installed [arguments]
-h, --help        Print this usage information.
-a, --[no-]all    Also list packages which are currently not active.
                  Active package have executables on `PATH`.
                  App bundles of packages on disk which have no executables
                  on `PATH` are non-active.

Run "dart help" to see global options.
''',
    ),
    (
      'uninstall',
      '''
Remove a globally installed Dart CLI tool.

Completely deletes all installed versions of <package> and all executables from
<package> placed on PATH.

Usage: dart uninstall <package>
-h, --help    Print this usage information.

Run "dart help" to see global options.
''',
    ),
  ];
  for (final (command, helpMessage) in commandsHelpmessages) {
    skippableTest('dart $command --help', timeout: longTimeout, () async {
      final result = await _runDartdev(
        fromDartdevSource,
        command,
        ['--help'],
        null,
        {},
      );
      expect(result.stdout, contains(helpMessage));
    });
  }

  skippableTest(
    'dart installed with no installations',
    timeout: longTimeout,
    () async {
      await inTempDir((tempUri) async {
        final binDir = Directory.fromUri(tempUri.resolve('install/bin'));

        final environment = {
          _dartDirectoryEnvKey: tempUri.toFilePath(),
          'PATH':
              '${binDir.path}$_pathEnvVarSeparator'
              '${Platform.environment['PATH']!}',
        };

        Future<RunProcessResult> runInstalled([
          List<String> arguments = const [],
        ]) => _runDartdev(
          fromDartdevSource,
          'installed',
          arguments,
          null,
          environment,
        );

        final emptyResult = await runInstalled();
        expect(
          emptyResult.stdout.trim(),
          equals(InstalledCommand.noToolsInstalledMessage),
        );
        expect(emptyResult.stderr, isEmpty);

        final emptyAllResult = await runInstalled(['--all']);
        expect(
          emptyAllResult.stdout.trim(),
          equals(InstalledCommand.noToolsInstalledMessage),
        );
        expect(emptyAllResult.stderr, isEmpty);

        final copiedPackage2Dir = Directory.fromUri(
          tempUri.resolve('dart_app/'),
        );
        await copyDirectory(_package2Dir, copiedPackage2Dir);
        await _runDartdev(
          fromDartdevSource,
          'install',
          [copiedPackage2Dir.path],
          null,
          environment,
        );

        // Delete the bin directory to inactivate the installed tool.
        if (binDir.existsSync()) {
          binDir.deleteSync(recursive: true);
        }

        final inactiveResult = await runInstalled();
        expect(
          inactiveResult.stdout.trim(),
          equals(InstalledCommand.noActiveToolsInstalledMessage),
        );
        expect(inactiveResult.stderr, isEmpty);
      });
    },
  );

  final argumentss = [
    (null, [_packageForTest]),
    (null, [_packageForTest, _packageVersion]),
    (null, ['$_packageForTest@$_packageVersion']),
    (null, ['$_packageForTest@{"version": "$_packageVersion"}']),
    (null, ['$_packageForTest@{version: $_packageVersion}']),
    (
      null,
      [_packageForTest, _packageVersion, '--hosted-url', 'https://pub.dev/'],
    ),
    (null, [_packageDir.path]),
    (_sdkUri, [_packageRelativePath.path]),
    (_packageDir.uri, ['.']),
  ];

  for (final (workingDirectory, arguments) in argumentss) {
    var testName = arguments.join(' ');
    if (workingDirectory != null) {
      testName += ' in ${workingDirectory.toFilePath()}';
    }

    skippableTest('dart install $testName', timeout: longTimeout, () async {
      await inTempDir((tempUri) async {
        final binDir = Directory.fromUri(tempUri.resolve('install/bin'));

        final environment = {
          _dartDirectoryEnvKey: tempUri.toFilePath(),
          'PATH':
              '${binDir.path}$_pathEnvVarSeparator${Platform.environment['PATH']!}',
        };

        final bool isLocalPathInstall =
            workingDirectory != null || arguments.contains(_packageDir.path);
        final Directory? copiedPackageDir = isLocalPathInstall
            ? await _copyPackageForTest(tempUri)
            : null;
        final effectiveWorkingDirectory = switch (workingDirectory) {
          final uri? when uri == _sdkUri => tempUri,
          final uri? when uri == _packageDir.uri => copiedPackageDir!.uri,
          final uri => uri,
        };
        final effectiveArguments = [
          for (final arg in arguments)
            if (arg == _packageDir.path) copiedPackageDir!.path else arg,
        ];

        final installResult = await _runDartdev(
          fromDartdevSource,
          'install',
          effectiveArguments,
          effectiveWorkingDirectory,
          environment,
        );
        // No hooks.
        expect(installResult.stdout, isNot(contains('Running build hooks')));
        expect(installResult.stdout, isNot(contains('Running link hooks')));

        await _runToolForTest(environment);

        final installedResult = await _runDartdev(
          fromDartdevSource,
          'installed',
          [],
          null,
          environment,
        );
        final installedLines = installedResult.stdout.split('\n');
        expect(installedLines.where((e) => e.isNotEmpty).length, equals(1));
        final installedLine = installedLines.first;
        expect(installedLine, startsWith(_packageForTest));
        if (arguments.contains(_packageVersion)) {
          expect(installedLine, equals('$_packageForTest $_packageVersion'));
        }
        if (arguments.contains(_packageRelativePath.toString())) {
          expect(
            installedLine,
            stringContainsInOrder([_packageRelativePath.toString(), '" at 20']),
          );
        }

        await _runDartdev(
          fromDartdevSource,
          'uninstall',
          [_packageForTest],
          null,
          environment,
        );
      });
    });
  }

  final argumentssGit = [
    ['git'],
    ['git', '--git-path', '--git-ref'],
    ['git-descriptor'],
  ];

  for (final testArguments in argumentssGit) {
    var testName = testArguments.join(' ');

    skippableTest('dart install $testName', timeout: longTimeout, () async {
      await inTempDir((tempUri) async {
        final gitUri = tempUri.resolve('app.git/');
        await Directory.fromUri(gitUri.resolve('bin/')).create(recursive: true);
        for (final file in [
          'pubspec.yaml',
          'bin/dart_app.dart',
          'bin/other_app.dart',
        ]) {
          await File.fromUri(
            _package2Dir.uri.resolve(file),
          ).copy(gitUri.resolve(file).toFilePath());
        }
        for (final commands in [
          ['init'],
          ['add', '.'],
          ['commit', '-m', '"Initial commit"'],
        ]) {
          final gitResult = await Process.run(
            'git',
            commands,
            workingDirectory: gitUri.toFilePath(),
          );
          if (gitResult.exitCode != 0) {
            throw ProcessException('git', commands, gitResult.stderr);
          }
        }
        final gitRef =
            ((await Process.run('git', [
                      'rev-parse',
                      'HEAD',
                    ], workingDirectory: gitUri.toFilePath())).stdout
                    as String)
                .trim();
        final gitPath = './';
        final List<String> arguments;
        if (testArguments.contains('git-descriptor')) {
          arguments = [
            'dart_app@{git: {url: ${gitUri.toFilePath()}, ref: $gitRef}}',
          ];
        } else {
          arguments = [
            gitUri.toFilePath(),
            if (testArguments.contains('--git-path')) ...[
              '--git-path',
              gitPath,
            ],
            if (testArguments.contains('--git-ref')) ...['--git-ref', gitRef],
          ];
        }

        final dartDataHome = tempUri.resolve('dart_home/');
        await Directory.fromUri(dartDataHome).create();
        final binDir = Directory.fromUri(dartDataHome.resolve('install/bin'));

        final environment = {
          _dartDirectoryEnvKey: dartDataHome.toFilePath(),
          'PATH':
              '${binDir.path}$_pathEnvVarSeparator${Platform.environment['PATH']!}',
        };

        await _runDartdev(
          fromDartdevSource,
          'install',
          arguments,
          null,
          environment,
        );

        final installedResult = await _runDartdev(
          fromDartdevSource,
          'installed',
          [],
          null,
          environment,
        );
        final installedLines = installedResult.stdout.split('\n');
        expect(installedLines.where((e) => e.isNotEmpty).length, equals(1));
        final installedLine = installedLines.first;
        expect(installedLine, startsWith(_gitPackageForTest));
        expect(installedLine, contains(' at "${gitRef.substring(0, 8)}"'));

        await _runDartdev(
          fromDartdevSource,
          'uninstall',
          [_gitPackageForTest],
          null,
          environment,
        );
      });
    });
  }

  skippableTest('dart install ~/.dart/install/bin/ not on PATH', () async {
    await inTempDir((tempUri) async {
      final environment = {_dartDirectoryEnvKey: tempUri.toFilePath()};

      await inTempDir((tempUri) async {
        final installResult = await _runDartdev(
          fromDartdevSource,
          'install',
          [_packageForTest],
          null,
          environment,
        );
        if (Platform.isWindows) {
          expect(
            installResult.stdout,
            stringContainsInOrder([
              'Warning: Dart installs executables into ',
              'which is not on your path.',
              "You can fix that by adding that directory to your system's ",
              '"Path" environment variable.',
              'A web search for "configure windows path" will show you how.',
            ]),
          );
        } else {
          expect(
            installResult.stdout,
            stringContainsInOrder([
              'Warning: Dart installs executables into',
              'You can fix that by adding this to your shell\'s config file ',
              'export PATH="\$PATH":',
            ]),
          );
        }
      });
    });
  });

  skippableTest(
    'dart install executable shadowed by pub global binstub',
    timeout: longTimeout,
    () async {
      await inTempDir((tempUri) async {
        const packageName = 'shadow_pkg';
        const firstTool = 'first_tool';
        const toolName = 'shadow_tool';
        final sdkConstraint = '^${Platform.version.split(' ').first}';
        final packageDir = Directory.fromUri(tempUri.resolve('$packageName/'))
          ..createSync(recursive: true);
        File.fromUri(packageDir.uri.resolve('pubspec.yaml')).writeAsStringSync(
          '''
name: $packageName
environment:
  sdk: '$sdkConstraint'
executables:
  $firstTool:
  $toolName:
''',
        );
        final binSourceDir = Directory.fromUri(packageDir.uri.resolve('bin/'))
          ..createSync();
        for (final exe in [firstTool, toolName]) {
          File.fromUri(
            binSourceDir.uri.resolve('$exe.dart'),
          ).writeAsStringSync('void main() {}\n');
        }

        final fakePubCacheBin = Directory.fromUri(
          tempUri.resolve('pub_cache/bin/'),
        )..createSync(recursive: true);

        void writePubBinstub(String exe) {
          final fileName = Platform.isWindows ? '$exe.bat' : exe;
          final binstubFile = File.fromUri(
            fakePubCacheBin.uri.resolve(fileName),
          );
          if (Platform.isWindows) {
            binstubFile.writeAsStringSync('''
@echo off
rem This file was created by pub v3.10.0.
rem Package: $packageName
rem Version: 1.0.0
rem Executable: $exe
rem Script: $exe
call dart pub global run $packageName:$exe %*
''');
          } else {
            binstubFile.writeAsStringSync('''
#!/usr/bin/env sh
# This file was created by pub v3.10.0.
# Package: $packageName
# Version: 1.0.0
# Executable: $exe
# Script: $exe
dart pub global run $packageName:$exe "\$@"
''');
            final chmod = Process.runSync('chmod', ['+x', binstubFile.path]);
            expect(chmod.exitCode, equals(0));
          }
        }

        // Only shadow the second executable initially to verify every declared
        // executable (not just `executables.first`) is checked.
        writePubBinstub(toolName);

        final binDir = Directory.fromUri(tempUri.resolve('install/bin'));
        final basePath = Platform.environment['PATH'] ?? '';

        // Case 1: install/bin is NOT on PATH, pub_cache/bin shadows 2nd tool.
        final envNotOnPath = {
          _dartDirectoryEnvKey: tempUri.toFilePath(),
          'PATH': '${fakePubCacheBin.path}$_pathEnvVarSeparator$basePath',
        };
        final resultNotOnPath = await _runDartdev(
          fromDartdevSource,
          'install',
          [packageDir.path],
          null,
          envNotOnPath,
        );
        expect(
          resultNotOnPath.stdout,
          stringContainsInOrder([
            'Warning: The installed executable `$toolName` is shadowed '
                'by a `dart pub global` binstub at ',
            'dart pub global deactivate $packageName\n\n'
                'Warning: Dart installs executables into ',
            'which is not on your path.',
            if (Platform.isWindows)
              'Make sure it appears before the shadowing directory.'
            else
              ':"\$PATH"',
          ]),
        );
        expect(
          resultNotOnPath.stdout,
          isNot(contains('executable `$firstTool` is shadowed')),
        );
        expect(resultNotOnPath.stdout, isNot(contains('Or place ')));

        // Case 2: ALL executables shadowed by pub_cache/bin, and install/bin IS
        // later on PATH (via a symlinked directory on POSIX to exercise
        // symlinked PATH entry dereferencing and the POSIX PATH fallback).
        writePubBinstub(firstTool);
        final String installBinOnPath;
        if (Platform.isWindows) {
          installBinOnPath = binDir.path;
        } else {
          final linkedBin = Link.fromUri(tempUri.resolve('linked_install_bin'))
            ..createSync(binDir.path);
          installBinOnPath = linkedBin.path;
        }
        final envLaterOnPath = {
          _dartDirectoryEnvKey: tempUri.toFilePath(),
          'PATH':
              '${fakePubCacheBin.path}$_pathEnvVarSeparator'
              '$installBinOnPath$_pathEnvVarSeparator$basePath',
        };
        final resultLaterOnPath = await _runDartdev(
          fromDartdevSource,
          'install',
          [packageDir.path],
          null,
          envLaterOnPath,
        );
        expect(
          resultLaterOnPath.stdout,
          stringContainsInOrder([
            'Warning: The installed executable `$firstTool` is shadowed '
                'by a `dart pub global` binstub at ',
            'Or place ',
            ' on your PATH.\n\n'
                'Warning: The installed executable `$toolName` is shadowed '
                'by a `dart pub global` binstub at ',
            'dart pub global deactivate $packageName',
            'Or place ',
            ' on your PATH.',
          ]),
        );
        expect(
          resultLaterOnPath.stdout,
          isNot(contains('which is not on your path.')),
        );

        // Case 3: install/bin is BEFORE pub_cache/bin -> no warning.
        final envBeforeOnPath = {
          _dartDirectoryEnvKey: tempUri.toFilePath(),
          'PATH':
              '${binDir.path}$_pathEnvVarSeparator'
              '${fakePubCacheBin.path}$_pathEnvVarSeparator$basePath',
        };
        final resultBeforeOnPath = await _runDartdev(
          fromDartdevSource,
          'install',
          [packageDir.path],
          null,
          envBeforeOnPath,
        );
        expect(resultBeforeOnPath.stdout, isNot(contains('Warning:')));

        // Case 4: 1st tool unshadowed, 2nd tool shadowed by a non-pub
        // executable earlier on PATH, with install/bin later on PATH.
        final otherBin = Directory.fromUri(tempUri.resolve('other_bin/'))
          ..createSync(recursive: true);
        final binstubName = Platform.isWindows ? '$toolName.bat' : toolName;
        final otherExe = File.fromUri(otherBin.uri.resolve(binstubName));
        if (Platform.isWindows) {
          otherExe.writeAsStringSync('@echo off\r\necho other\r\n');
        } else {
          otherExe.writeAsStringSync('#!/usr/bin/env sh\necho other\n');
          final chmod = Process.runSync('chmod', ['+x', otherExe.path]);
          expect(chmod.exitCode, equals(0));
        }
        final envOtherShadow = {
          _dartDirectoryEnvKey: tempUri.toFilePath(),
          'PATH':
              '${otherBin.path}$_pathEnvVarSeparator'
              '${binDir.path}$_pathEnvVarSeparator$basePath',
        };
        final resultOtherShadow = await _runDartdev(
          fromDartdevSource,
          'install',
          [packageDir.path],
          null,
          envOtherShadow,
        );
        expect(
          resultOtherShadow.stdout,
          stringContainsInOrder([
            'Warning: The installed executable `$toolName` is shadowed by ',
            'To use the `dart install` version, place ',
            ' on your PATH.',
          ]),
        );
        expect(
          resultOtherShadow.stdout,
          isNot(contains('executable `$firstTool` is shadowed')),
        );
        expect(
          resultOtherShadow.stdout,
          isNot(contains('dart pub global deactivate')),
        );
        expect(
          resultOtherShadow.stdout,
          isNot(contains('which is not on your path.')),
        );

        // Case 5: non-pub shadowing when install/bin is NOT on PATH -> omits
        // duplicate `place ... before ...` sentence before not-on-PATH warning.
        final envOtherNotOnPath = {
          _dartDirectoryEnvKey: tempUri.toFilePath(),
          'PATH': '${otherBin.path}$_pathEnvVarSeparator$basePath',
        };
        final resultOtherNotOnPath = await _runDartdev(
          fromDartdevSource,
          'install',
          [packageDir.path],
          null,
          envOtherNotOnPath,
        );
        expect(
          resultOtherNotOnPath.stdout,
          stringContainsInOrder([
            'Warning: The installed executable `$toolName` is shadowed by ',
            '\n\nWarning: Dart installs executables into ',
            'which is not on your path.',
          ]),
        );
        expect(
          resultOtherNotOnPath.stdout,
          isNot(contains('To use the `dart install` version, place ')),
        );
      });
    },
  );

  skippableTest(
    'dart install dart_app (with build hooks and code assets)',
    timeout: longTimeout,
    () async {
      await inTempDir((tempUri) async {
        final binDir = Directory.fromUri(tempUri.resolve('install/bin'));

        final environment = {
          _dartDirectoryEnvKey: tempUri.toFilePath(),
          'PATH':
              '${binDir.path}$_pathEnvVarSeparator${Platform.environment['PATH']!}',
        };

        await nativeAssetsTest('dart_app', (dartAppUri) async {
          // Add a second executable.
          final entryPoint1 = File.fromUri(
            dartAppUri.resolve('bin/dart_app.dart'),
          );
          final entryPoint2 = File.fromUri(
            dartAppUri.resolve('bin/dart_app_copy.dart'),
          );
          final entryPoint1Contents = await entryPoint1.readAsString();
          final entryPoint2Contents = entryPoint1Contents.replaceAll('5', '42');
          await entryPoint2.writeAsString(entryPoint2Contents);
          final pubspecFile = File.fromUri(dartAppUri.resolve('pubspec.yaml'));
          final pubspecOld = pubspecFile.readAsStringSync().replaceAll(
            '\r\n',
            '\n',
          );
          final pubspecNew = pubspecOld.replaceAll(
            '''executables:
  dart_app:'''
                .replaceAll('\r\n', '\n'),
            '''executables:
  dart_app:
  dart_app_copy:'''
                .replaceAll('\r\n', '\n'),
          );
          expect(pubspecNew, isNot(equals(pubspecOld)));
          pubspecFile.writeAsStringSync(pubspecNew);

          final installResult = await _runDartdev(
            fromDartdevSource,
            'install',
            [dartAppUri.toFilePath()],
            null,
            environment,
          );

          expect(installResult.stdout, contains('Running build hooks'));
          expect(installResult.stdout, contains('Running link hooks'));

          for (final (tool, someInt) in [
            ('dart_app', 5),
            ('dart_app_copy', 42),
          ]) {
            final toolResult = await runProcess(
              // Note this has `runInShell: true` under it to ensure PATHEXT is used on
              // Windows so that invoking an executable without extension works.
              executable: Uri.file(tool),
              // Run in some unrelated directory ensuring PATH is picked up.
              workingDirectory: Directory.systemTemp.uri,
              logger: logger,
              environment: environment,
            );
            expect(
              toolResult.stdout,
              stringContainsInOrder([
                'add($someInt, 6) = ${someInt + 6}',
                'subtract($someInt, 6) = ${someInt - 6}',
              ]),
            );
            expect(toolResult.exitCode, 0);
          }
        });
      });
    },
  );

  skippableTest('dart install --overwrite', timeout: longTimeout, () async {
    await inTempDir((tempUri) async {
      final binDir = Directory.fromUri(tempUri.resolve('install/bin'));

      final environment = {
        _dartDirectoryEnvKey: tempUri.toFilePath(),
        'PATH':
            '${binDir.path}$_pathEnvVarSeparator${Platform.environment['PATH']!}',
      };

      await nativeAssetsTest('dart_app', (dartAppUri) async {
        await _runDartdev(
          fromDartdevSource,
          'install',
          [dartAppUri.toFilePath()],
          null,
          environment,
        );

        // Not overwriting, but the same package is fine.
        await _runDartdev(
          fromDartdevSource,
          'install',
          [dartAppUri.toFilePath()],
          null,
          environment,
        );

        final pubspecFile = File.fromUri(dartAppUri.resolve('pubspec.yaml'));
        final pubspecContents = await pubspecFile.readAsString();
        final pubspecContentsNew = pubspecContents.replaceFirst(
          'dart_app',
          'a_different_name',
        );
        await pubspecFile.writeAsString(pubspecContentsNew);

        // Trying to install an executable with the same name from a different
        // package should fail.
        await _runDartdev(
          fromDartdevSource,
          'install',
          [dartAppUri.toFilePath()],
          null,
          environment,
          expectedExitCode: errorExitCode,
        );

        // Overwriting is fine.
        await _runDartdev(
          fromDartdevSource,
          'install',
          [dartAppUri.toFilePath(), '--overwrite'],
          null,
          environment,
        );

        // Using --overwrite leads to inactive versions.
        // `dart installed --all` should also report the non-active versions.
        for (final all in [true, false]) {
          final installedResult = await _runDartdev(
            fromDartdevSource,
            'installed',
            [if (all) '--all'],
            null,
            environment,
          );
          final installedLines = installedResult.stdout
              .split('\n')
              .where((e) => e.isNotEmpty)
              .toList();
          if (all) {
            expect(installedLines, hasLength(2));
            expect(installedLines, contains(startsWith('dart_app')));
          } else {
            expect(installedLines, hasLength(1));
            expect(installedLines, isNot(contains(startsWith('dart_app'))));
          }
        }
      });
    });
  });

  skippableTest('dart install check exit codes', timeout: longTimeout, () async {
    await inTempDir((tempUri) async {
      final binDir = Directory.fromUri(tempUri.resolve('install/bin'));

      final environment = {
        _dartDirectoryEnvKey: tempUri.toFilePath(),
        'PATH':
            '${binDir.path}$_pathEnvVarSeparator${Platform.environment['PATH']!}',
      };

      const appName = 'test_app';
      final dartAppUri = tempUri.resolve('$appName/');
      final pubspec = File.fromUri(dartAppUri.resolve('pubspec.yaml'));
      await pubspec.create(recursive: true);
      await pubspec.writeAsString(
        jsonEncode(
          PubspecYamlFileSyntax(
            name: appName,
            environment: EnvironmentSyntax(
              sdk: '^${Platform.version.split(' ').first}',
            ),
            executables: {appName: appName},
          ).json,
        ),
      );
      final mainFile = File.fromUri(dartAppUri.resolve('bin/$appName.dart'));
      await mainFile.create(recursive: true);
      mainFile.writeAsString('''
import 'dart:io';

void main(List<String> args) {
  exit(int.parse(args.first));
}
''');
      await _runDartdev(
        fromDartdevSource,
        'install',
        [dartAppUri.toFilePath()],
        null,
        environment,
      );

      const testExitCode = 55;
      final toolResult = await runProcess(
        // Note this has `runInShell: true` under it to ensure PATHEXT is used on
        // Windows so that invoking an executable without extension works.
        executable: Uri.file(appName),
        // Run in some unrelated directory ensuring PATH is picked up.
        workingDirectory: Directory.systemTemp.uri,
        arguments: ['$testExitCode'],
        logger: logger,
        environment: environment,
        expectedExitCode: testExitCode,
      );
      expect(toolResult.exitCode, testExitCode);
    });
  });

  skippableTest(
    'dart install without executables section',
    timeout: longTimeout,
    () async {
      await inTempDir((tempUri) async {
        final binDir = Directory.fromUri(tempUri.resolve('install/bin'));

        final environment = {
          _dartDirectoryEnvKey: tempUri.toFilePath(),
          'PATH':
              '${binDir.path}$_pathEnvVarSeparator${Platform.environment['PATH']!}',
        };

        const appName = 'test_app';
        final dartAppUri = tempUri.resolve('$appName/');
        final pubspec = File.fromUri(dartAppUri.resolve('pubspec.yaml'));
        await pubspec.create(recursive: true);
        for (final script in [appName, 'other_app']) {
          final file = File.fromUri(dartAppUri.resolve('bin/$script.dart'));
          await file.create(recursive: true);
          await file.writeAsString('void main() {}\n');
        }

        for (final (executablesSection, expectedError) in [
          ('', 'The pubspec.yaml contained no executables section.'),
          (
            'executables: {}\n',
            'The pubspec.yaml executables section contained no executables.',
          ),
        ]) {
          await pubspec.writeAsString('''
name: $appName
environment:
  sdk: '^${Platform.version.split(' ').first}'
$executablesSection''');

          final installResult = await _runDartdev(
            fromDartdevSource,
            'install',
            [dartAppUri.toFilePath()],
            null,
            environment,
            expectedExitCode: errorExitCode,
          );

          expect(installResult.stderr, contains(expectedError));
          expect(binDir.existsSync(), isFalse);
        }
      });
    },
  );

  skippableTest(
    'dart install hooks user-defines and failures',
    timeout: longTimeout,
    () async {
      await inTempDir((tempUri) async {
        final binDir = Directory.fromUri(tempUri.resolve('install/bin'));

        final environment = {
          _dartDirectoryEnvKey: tempUri.toFilePath(),
          'PATH':
              '${binDir.path}$_pathEnvVarSeparator${Platform.environment['PATH']!}',
        };

        const packageName = 'test_app';
        final dartAppUri = tempUri.resolve('$packageName/');
        final pubspec = File.fromUri(dartAppUri.resolve('pubspec.yaml'));
        await pubspec.create(recursive: true);
        final mainFile = File.fromUri(
          dartAppUri.resolve('bin/$packageName.dart'),
        );
        await mainFile.create(recursive: true);
        mainFile.writeAsString('''
void main(List<String> args) { }
''');
        final buildHookFile = File.fromUri(
          dartAppUri.resolve('hook/build.dart'),
        );
        await buildHookFile.create(recursive: true);
        buildHookFile.writeAsString('''
import 'package:hooks/hooks.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    final myUserDefine = input.userDefines['my_user_define'];
    if (myUserDefine == null) {
      throw Exception('Expected a user define');
    }
  });
}
''');
        for (final addUserDefine in [true, false]) {
          await pubspec.writeAsString(
            jsonEncode(
              PubspecYamlFileSyntax(
                name: packageName,
                environment: EnvironmentSyntax(
                  sdk: '^${Platform.version.split(' ').first}',
                ),
                executables: {packageName: packageName},
                dependencies: {
                  'hooks': PathDependencySourceSyntax(
                    path$: sdkRootUri
                        .resolve('third_party/pkg/native/pkgs/hooks/')
                        .toFilePath(),
                  ),
                },
                dependencyOverrides: {
                  'record_use': PathDependencySourceSyntax(
                    path$: sdkRootUri
                        .resolve('third_party/pkg/native/pkgs/record_use/')
                        .toFilePath(),
                  ),
                },
                hooks: HooksSyntax(
                  userDefines: {
                    packageName: {
                      if (addUserDefine) 'my_user_define': 'a_value,',
                    },
                  },
                ),
              ).json,
            ),
          );
          final installResult = await _runDartdev(
            fromDartdevSource,
            'install',
            [dartAppUri.toFilePath()],
            null,
            environment,
            expectedExitCode: addUserDefine ? 0 : errorExitCode,
          );
          if (addUserDefine) {
            expect(installResult.exitCode, equals(0));
            expect(installResult.stderr, isEmpty);
          } else {
            // Check that build hook failures are surfaced and that error messages
            // are visible.
            expect(installResult.exitCode, equals(errorExitCode));
            expect(installResult.stderr, contains('Expected a user define'));
          }
        }
      });
    },
  );

  skippableTest(
    'dart install from path uses package as root for pub resolution',
    timeout: longTimeout,
    () async {
      await inTempDir((tempUri) async {
        final binDir = Directory.fromUri(tempUri.resolve('install/bin'));
        final environment = {
          _dartDirectoryEnvKey: tempUri.toFilePath(),
          'PATH':
              '${binDir.path}$_pathEnvVarSeparator${Platform.environment['PATH']!}',
        };

        final fixturesUri = tempUri.resolve('fixtures/');
        await copyDirectory(
          _installPathResolutionDir,
          Directory.fromUri(fixturesUri),
        );

        const appName = 'test_app';
        final appWithOverridesUri = fixturesUri.resolve('app_with_overrides/');
        final wsAppUri = fixturesUri.resolve('workspace/pkgs/$appName/');

        Future<void> installAndVerify(
          String expectedOutput, {
          required List<String> installArgs,
          Uri? workingDirectory,
        }) async {
          await _runDartdev(
            fromDartdevSource,
            'install',
            installArgs,
            workingDirectory,
            environment,
          );
          final toolResult = await runProcess(
            executable: Uri.file(appName),
            workingDirectory: Directory.systemTemp.uri,
            logger: logger,
            environment: environment,
          );
          expect(toolResult.exitCode, 0);
          expect(toolResult.stdout.trim(), equals(expectedOutput));
        }

        // 1. Relative path dependency_overrides in pubspec.yaml.
        await installAndVerify(
          'from_dep_v2',
          installArgs: [appWithOverridesUri.toFilePath()],
        );

        // Verify the redirecting pubspec.lock in the app bundle works with
        // `dart installed`.
        final installedResult = await _runDartdev(
          fromDartdevSource,
          'installed',
          [],
          null,
          environment,
        );
        expect(
          installedResult.stdout.trim(),
          stringContainsInOrder([
            '$appName 1.2.3 from "',
            appWithOverridesUri.toFilePath(),
            '" at 20',
          ]),
        );

        // 2. Separate pubspec_overrides.yaml takes precedence over pubspec.yaml
        // (also testing relative `@` path descriptor syntax).
        await installAndVerify(
          'from_dep_v3',
          installArgs: ['$appName@{path: app_with_pubspec_overrides}'],
          workingDirectory: fixturesUri,
        );

        // 3. Pub workspace member (`resolution: workspace`) where sibling
        // workspace package and workspace-level dependency_overrides live in
        // the workspace root pubspec.yaml.
        await installAndVerify(
          'from_dep_v2+from_ws_sibling',
          installArgs: [wsAppUri.toFilePath()],
        );
      });
    },
  );

  skippableTest(
    'dart install uninstalls old versions',
    timeout: longTimeout,
    () async {
      await inTempDir((tempUri) async {
        final binDir = Directory.fromUri(tempUri.resolve('install/bin'));

        final environment = {
          _dartDirectoryEnvKey: tempUri.toFilePath(),
          'PATH':
              '${binDir.path}$_pathEnvVarSeparator${Platform.environment['PATH']!}',
        };

        final copiedPackageDir = await _copyPackageForTest(tempUri);

        // Install two versions.
        await _runDartdev(
          fromDartdevSource,
          'install',
          ['.'],
          copiedPackageDir.uri,
          environment,
        );
        final installResult = await _runDartdev(
          fromDartdevSource,
          'install',
          [_packageForTest, _packageVersion],
          null,
          environment,
        );
        expect(
          installResult.stdout,
          stringContainsInOrder(['Uninstalling ', _packageForTest]),
        );

        // `--all` should also report the non-active versions.
        Future<List<String>> runInstalled() async {
          final installedResult = await _runDartdev(
            fromDartdevSource,
            'installed',
            ['--all'],
            null,
            environment,
          );
          final installedLines = installedResult.stdout
              .split('\n')
              .where((e) => e.isNotEmpty)
              .toList();
          return installedLines;
        }

        expect(await runInstalled(), hasLength(1));

        // `uninstall` uninstalls all versions.
        await _runDartdev(
          fromDartdevSource,
          'uninstall',
          [_packageForTest],
          null,
          environment,
        );
        expect(
          await runInstalled(),
          equals([InstalledCommand.noToolsInstalledMessage]),
        );
      });
    },
  );

  skippableTest('dart uninstall', timeout: longTimeout, () async {
    await inTempDir((tempUri) async {
      final environment = {_dartDirectoryEnvKey: tempUri.toFilePath()};

      // `uninstall` should have a non-zero exit if nothing was uninstalled.
      await _runDartdev(
        fromDartdevSource,
        'uninstall',
        [_packageForTest],
        null,
        environment,
        expectedExitCode: errorExitCode,
      );
    });
  });

  skippableTest('dart uninstall while running', timeout: longTimeout, () async {
    await inTempDir((tempUri) async {
      final binDir = Directory.fromUri(tempUri.resolve('install/bin'));

      final environment = {
        _dartDirectoryEnvKey: tempUri.toFilePath(),
        'PATH':
            '${binDir.path}$_pathEnvVarSeparator${Platform.environment['PATH']!}',
      };

      const packageName = 'test_app';
      final dartAppUri = tempUri.resolve('$packageName/');
      final pubspec = File.fromUri(dartAppUri.resolve('pubspec.yaml'));
      await pubspec.create(recursive: true);
      await pubspec.writeAsString(
        jsonEncode(
          PubspecYamlFileSyntax(
            name: packageName,
            environment: EnvironmentSyntax(
              sdk: '^${Platform.version.split(' ').first}',
            ),
            executables: {packageName: packageName},
          ).json,
        ),
      );
      final mainFile = File.fromUri(
        dartAppUri.resolve('bin/$packageName.dart'),
      );
      await mainFile.create(recursive: true);
      await mainFile.writeAsString('''
import 'dart:convert';
import 'dart:io';

void main(List<String> args) async {
  stdout.writeln('ready');
  await stdout.flush();
  await stdin
      .transform(utf8.decoder)
      .transform(const LineSplitter())
      .firstWhere((line) => line == 'done', orElse: () => '');
}
''');
      Future<RunProcessResult> doInstall(int expectedExitCode) async {
        return await _runDartdev(
          fromDartdevSource,
          'install',
          [dartAppUri.toFilePath()],
          null,
          environment,
          expectedExitCode: expectedExitCode,
        );
      }

      await doInstall(0);

      final runningProcess = await Process.start(
        packageName,
        [],
        environment: environment,
        runInShell: true,
      );
      final ready = Completer<void>();
      final stdoutSub = runningProcess.stdout
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen(
            (line) {
              if (line == 'ready' && !ready.isCompleted) {
                ready.complete();
              }
            },
            onDone: () {
              if (!ready.isCompleted) {
                ready.completeError(
                  StateError('$packageName exited before becoming ready.'),
                );
              }
            },
          );
      final stderrSub = runningProcess.stderr
          .transform(utf8.decoder)
          .listen(logger.severe);

      try {
        await ready.future;

        final installWhileRunningResult = await doInstall(
          Platform.isWindows ? errorExitCode : 0,
        );
        if (Platform.isWindows) {
          expect(
            installWhileRunningResult.stderr,
            contains('The application might be in use.'),
          );
        } else {
          expect(installWhileRunningResult.stderr, isEmpty);
        }

        final uninstallWhileRunningResult = await _runDartdev(
          fromDartdevSource,
          'uninstall',
          [packageName],
          null,
          environment,
          expectedExitCode: Platform.isWindows ? errorExitCode : 0,
        );
        if (Platform.isWindows) {
          expect(
            uninstallWhileRunningResult.stderr,
            contains('The application might be in use.'),
          );
        } else {
          expect(uninstallWhileRunningResult.stderr, isEmpty);
        }
      } finally {
        // Signal the helper app to exit via stdin rather than calling
        // `runningProcess.kill()`. On Windows, `runInShell: true` spawns
        // `cmd.exe` to execute the `.bat` shim, and killing `cmd.exe` does not
        // terminate the child Dart process.
        try {
          runningProcess.stdin.writeln('done');
          await runningProcess.stdin.close();
        } on IOException {
          // Ignore if the process has already exited.
        }
        await runningProcess.exitCode;
        await stdoutSub.cancel();
        await stderrSub.cancel();
      }
    });
  });
}

Future<RunProcessResult> _runDartdev(
  bool fromDartdevSource,
  String command,
  List<String> arguments,
  Uri? workingDirectory,
  Map<String, String> environment, {
  int expectedExitCode = 0,
}) async {
  final installResult = await runDart(
    arguments: [
      if (fromDartdevSource) _dartDevEntryScriptUri.toFilePath(),
      command,
      ...arguments,
    ],
    workingDirectory: workingDirectory,
    logger: logger,
    environment: environment,
    expectExitCodeZero: false,
  );
  expect(installResult.exitCode, equals(expectedExitCode));
  return installResult;
}

/// Runs [_cliToolForTest] and expects the help message.
Future<RunProcessResult> _runToolForTest(
  Map<String, String> environment,
) async {
  final toolResult = await runProcess(
    // Note this has `runInShell: true` under it to ensure PATHEXT is used on
    // Windows so that invoking an executable without extension works.
    executable: Uri.file(_cliToolForTest),
    arguments: ['--help'],
    // Run in some unrelated directory ensuring PATH is picked up.
    workingDirectory: Directory.systemTemp.uri,
    logger: logger,
    environment: environment,
  );
  expect(
    toolResult.stdout,
    stringContainsInOrder([
      'Tools for binary size analysis of Dart VM AOT snapshots.',
    ]),
  );
  expect(toolResult.exitCode, 0);
  return toolResult;
}

/// Copies [_packageDir] into [tempUri] as a standalone package so running
/// `dart install` on it does not run `pub get` on the live SDK root workspace.
Future<Directory> _copyPackageForTest(Uri tempUri) async {
  final targetDir = Directory.fromUri(tempUri.resolveUri(_packageRelativePath));
  await copyDirectory(_packageDir, targetDir);
  final pubspecFile = File.fromUri(targetDir.uri.resolve('pubspec.yaml'));
  final pubspec = YamlEditor(await pubspecFile.readAsString());
  pubspec.remove(['resolution']);
  pubspec.remove(['dev_dependencies']);
  pubspec.update(
    ['dependency_overrides'],
    {
      for (final package in ['args', 'collection', 'path'])
        package: {
          'path': _sdkUri
              .resolve('third_party/pkg/core/pkgs/$package/')
              .toFilePath(),
        },
      'meta': {'path': _sdkUri.resolve('pkg/meta/').toFilePath()},
    },
  );
  await pubspecFile.writeAsString(pubspec.toString());
  return targetDir;
}
