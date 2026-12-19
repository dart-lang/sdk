// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';
import 'dart:io';

import 'package:dartdev/src/commands/build.dart';
import 'package:dartdev/src/install/file_system.dart';
import 'package:dartdev/src/install/pub_formats.dart';
import 'package:dartdev/src/native_assets.dart';
import 'package:front_end/src/api_prototype/compiler_options.dart'
    show Verbosity;
import 'package:path/path.dart' as p;
import 'package:pub/pub.dart';
import 'package:pub_formats/pub_formats.dart';
import 'package:yaml/yaml.dart';

import '../core.dart';
import '../progress.dart';
import '../telemetry/target_package.dart';

class InstallCommand extends DartdevCommand {
  static const cmdName = 'install';
  static const cmdDescription =
      '''Install or upgrade a Dart CLI tool for global use.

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

See https://dart.dev/to/package-descriptors for more details.''';
  static const int genericErrorExitCode = 255;

  static const gitRefOption = 'git-ref';
  static const gitPathOption = 'git-path';

  @override
  String get invocation {
    final superNoArguments = super.invocation.replaceAll(' [arguments]', '');
    return '$superNoArguments <package>[@<descriptor>]';
  }

  @override
  CommandCategory get commandCategory => CommandCategory.global;

  final OnTargetPackageResolved? onTargetPackageResolved;

  InstallCommand({bool verbose = false, this.onTargetPackageResolved})
    : super(cmdName, cmdDescription, verbose) {
    argParser.addOption(
      gitPathOption,
      help:
          'Path of git package in repository. '
          'Only applies when using a git url for <package>.',
      hide: true,
    );

    argParser.addOption(
      gitRefOption,
      help:
          'Git branch or commit to be retrieved. '
          'Only applies when using a git url for <package>.',
      hide: true,
    );

    argParser.addFlag(
      'overwrite',
      negatable: false,
      help: 'Overwrite executables from other packages with the same name.',
    );

    argParser.addOption(
      'hosted-url',
      abbr: 'u',
      help:
          'A custom pub server URL for the package. '
          'Only applies when using a package name for <package>.',
      hide: true,
    );
  }

  /// Parses the arguments.
  ///
  /// Reports usage errors to user if the wrong number or arguments or the wrong
  /// flags are passed.
  InstallCommandParsedArguments _parseArguments() {
    final argResults = this.argResults!;

    final overwrite = argResults.flag('overwrite');

    Iterable<String> args = argResults.rest;

    String readArg([String error = '']) {
      if (args.isEmpty) usageException(error);
      final arg = args.first;
      args = args.skip(1);
      return arg;
    }

    final firstArgument = readArg('Specify a package to install.');
    final gitPath = argResults.option(gitPathOption);
    var gitRef = argResults.option(gitRefOption);

    final atIndex = firstArgument.indexOf('@');
    if (firstArgument.startsWith('git@') || atIndex == -1) {
      final sourceKind = _sourceKindFromArgument(firstArgument);
      final versionConstraint = sourceKind == RemoteSourceKind.hosted
          ? (args.isEmpty ? 'any' : readArg())
          : null;

      if (sourceKind != RemoteSourceKind.git &&
          (gitPath != null || gitRef != null)) {
        usageException(
          'Options `--$gitPathOption` and `--$gitRefOption` '
          'can only be used with a git source.',
        );
      }

      final hostedUrl = argResults.option('hosted-url');
      if (sourceKind != RemoteSourceKind.hosted && hostedUrl != null) {
        usageException(
          'Option `--hosted-url` can only be used with a hosted source.',
        );
      }

      if (args.isNotEmpty) {
        usageException(
          'Too many arguments, did not expect "${args.join(' ')}"',
        );
      }
      return NonDescriptorInstallCommandParsedArguments(
        source: firstArgument,
        sourceKind: sourceKind,
        versionConstraint: versionConstraint,
        gitPath: gitPath,
        gitRef: gitRef,
        hostedUrl: hostedUrl,
        overwrite: overwrite,
      );
    } else {
      if (gitPath != null || gitRef != null) {
        usageException(
          'Options `--$gitPathOption` and `--$gitRefOption` '
          'cannot be used with the @ descriptor syntax.',
        );
      }
      final Object? descriptor;
      final packageName = firstArgument.substring(0, atIndex);
      final descriptorString = firstArgument.substring(atIndex + 1);
      try {
        descriptor = loadYaml(descriptorString);
      } on FormatException catch (e) {
        usageException(
          'Could not parse (what comes after @) "$descriptorString": $e',
        );
      }
      return DescriptorInstallCommandParsedArguments(
        packageName: packageName,
        descriptor: descriptor,
        overwrite: overwrite,
      );
    }
  }

  Future<String> _findPackageName(
    InstallCommandParsedArguments parsedArgs,
  ) async {
    switch (parsedArgs) {
      case DescriptorInstallCommandParsedArguments _:
        return parsedArgs.packageName;
      case NonDescriptorInstallCommandParsedArguments _:
        switch (parsedArgs.sourceKind) {
          case RemoteSourceKind.git:
            return await withProgressGracePeriod(
              () => getPackageNameFromGitRepo(
                parsedArgs.source,
                ref: parsedArgs.gitRef,
                path: parsedArgs.gitPath,
                relativeTo: Directory.current.path,
                tagPattern: null,
              ),
              progressGracePeriod: progressGracePeriod,
            );
          case RemoteSourceKind.hosted:
            return parsedArgs.source;
          case RemoteSourceKind.path:
            final pubspecFile = File.fromUri(
              Directory(parsedArgs.source).absolute.uri.resolve('pubspec.yaml'),
            );
            if (!await pubspecFile.exists()) {
              usageException('No pubspec found in ${pubspecFile.path}.');
            }
            final pubspecYaml = PubspecYamlFile.loadSync(pubspecFile);
            return pubspecYaml.name;
        }
    }
  }

  /// Creates a helper package to pull in the requested package as a dependency.
  ///
  /// The user provides us either with (1) a package name plus optional version
  /// constraint, (2) a git repo, or (3) a local path. In order to avoid
  /// reimplementing pub's knowledge about how to pull in (1) and (2), we create
  /// a package with a dependency on the package that the user wants to install.
  /// Subsequently, we run `pub get` to let pub pull in dependencies, and we use
  /// the `package_graph.json` to find the root of the package that was pulled
  /// in by pub.
  static void createHelperPackagePubspec({
    required InstallCommandParsedArguments parsedArgs,
    required String packageName,
    required Directory helperPackageDir,
  }) {
    final tempPubspec = File.fromUri(
      helperPackageDir.uri.resolve('pubspec.yaml'),
    );
    final descriptor = switch (parsedArgs) {
      DescriptorInstallCommandParsedArguments _ => parsedArgs.descriptor,
      NonDescriptorInstallCommandParsedArguments _ =>
        switch (parsedArgs.sourceKind) {
          RemoteSourceKind.git => {
            'git': {
              'url': parsedArgs.source,
              if (parsedArgs.gitPath != null) 'path': parsedArgs.gitPath!,
              if (parsedArgs.gitRef != null) 'ref': parsedArgs.gitRef!,
            },
          },
          RemoteSourceKind.hosted => {
            'hosted': ?parsedArgs.hostedUrl,
            'version': parsedArgs.versionConstraint!,
          },
          RemoteSourceKind.path => {
            'path': Directory(parsedArgs.source).absolute.path,
          },
        },
    };

    final helperPackagePubspec = <String, Object?>{
      'name': _helperPackageName,
      'environment': {'sdk': '^${Platform.version.split(' ').first}'},
      'dependencies': {packageName: descriptor},
    };
    tempPubspec.writeAsStringSync(
      JsonEncoder.withIndent('  ').convert(helperPackagePubspec),
    );
  }

  static const _helperPackageName = 'dart_install_helper_package';

  static Future<void> resolveHelperPackage(Directory helperPackageDir) async {
    try {
      await ensurePubspecResolved(
        helperPackageDir.path,
        progressGracePeriod: progressGracePeriod,
      );
    } on ResolutionFailedException catch (e) {
      installException(e.message);
    }
  }

  /// Writes a redirecting `pubspec.lock` for a local path package into
  /// [targetLockFile], recording only the root [packageName] entry pointing to
  /// [sourcePath] (matching `pub global activate --source path`).
  static void createLocalRedirectingLockFile({
    required String packageName,
    required String sourcePath,
    required PubspecYamlFileSyntax pubspecYaml,
    required File targetLockFile,
  }) {
    final lockFileSyntax = PubspecLockFileSyntax(
      packages: {
        packageName: PackageSyntax(
          dependency: .directMain,
          description: PathPackageDescriptionSyntax(
            path$: Directory(sourcePath).absolute.path,
            relative: false,
          ),
          source: .path$,
          version: pubspecYaml.version ?? '0.0.0',
        ),
      },
      sdks: SDKsSyntax(dart: '^${Platform.version.split(' ').first}'),
    );
    targetLockFile.writeAsStringSync(
      JsonEncoder.withIndent('  ').convert(lockFileSyntax.json),
    );
  }

  /// Resolves the package to install.
  ///
  /// Resolves either in-place for a local path package, or via a temporary
  /// helper package for hosted and git packages.
  static Future<ResolvedInstallPackage> resolvePackageToInstall({
    required InstallCommandParsedArguments parsedArgs,
    required String packageName,
    required Directory tempDirectory,
  }) async {
    if (parsedArgs.sourcePath case final sourcePath?) {
      return await _resolveLocalPackage(
        packageName: packageName,
        sourcePath: sourcePath,
        tempDirectory: tempDirectory,
      );
    }
    return await _resolveRemotePackage(
      parsedArgs: parsedArgs,
      packageName: packageName,
      tempDirectory: tempDirectory,
    );
  }

  static Future<ResolvedInstallPackage> _resolveLocalPackage({
    required String packageName,
    required String sourcePath,
    required Directory tempDirectory,
  }) async {
    final sourcePackageRootDirectory = Directory.fromUri(
      Directory(sourcePath).absolute.uri.normalizePath(),
    ).ensureEndWithSeparator;
    final sourcePackagePubspecFile = File.fromUri(
      sourcePackageRootDirectory.uri.resolve('pubspec.yaml'),
    );
    if (!await sourcePackagePubspecFile.exists()) {
      installException(
        'No pubspec found in ${sourcePackagePubspecFile.path}.',
      );
    }
    final pubspecYaml = PubspecYamlFile.loadSync(sourcePackagePubspecFile);
    if (pubspecYaml.name != packageName) {
      installException(
        'Package name "$packageName" does not match '
        '"${pubspecYaml.name}" in ${sourcePackagePubspecFile.path}.',
      );
    }
    await resolveHelperPackage(sourcePackageRootDirectory);
    final packageConfigUri = await DartNativeAssetsBuilder.ensurePackageConfig(
      sourcePackageRootDirectory.uri,
    );
    if (packageConfigUri == null) {
      installException(
        'Could not find package config for ${sourcePackageRootDirectory.path}.',
      );
    }
    final packageConfigFile = File.fromUri(packageConfigUri);
    final workspacePubspecUri =
        await DartNativeAssetsBuilder.findWorkspacePubspec(
          packageConfigUri,
        ) ??
        sourcePackagePubspecFile.uri;
    final workspacePubspecFile = File.fromUri(workspacePubspecUri);
    final lockFileForBundle = File.fromUri(
      tempDirectory.uri.resolve('pubspec.lock'),
    );
    createLocalRedirectingLockFile(
      packageName: packageName,
      sourcePath: sourcePath,
      pubspecYaml: pubspecYaml,
      targetLockFile: lockFileForBundle,
    );
    return (
      sourcePackageRootDirectory: sourcePackageRootDirectory,
      sourcePackagePubspecFile: sourcePackagePubspecFile,
      workspacePubspecFile: workspacePubspecFile,
      packageConfigFile: packageConfigFile,
      lockFileForBundle: lockFileForBundle,
      appBundleDirectory: DartInstallDirectory().localAppBundle(packageName),
      isLocalPath: true,
      targetPackage: null,
    );
  }

  static Future<ResolvedInstallPackage> _resolveRemotePackage({
    required InstallCommandParsedArguments parsedArgs,
    required String packageName,
    required Directory tempDirectory,
  }) async {
    final helperPackageDirectory = Directory.fromUri(
      tempDirectory.uri.resolve('helperPackage/'),
    );
    helperPackageDirectory.createSync();
    createHelperPackagePubspec(
      helperPackageDir: helperPackageDirectory,
      packageName: packageName,
      parsedArgs: parsedArgs,
    );
    await resolveHelperPackage(helperPackageDirectory);

    final helperPackageLockFile = File.fromUri(
      helperPackageDirectory.uri.resolve('pubspec.lock'),
    );
    final helperPackageConfigFile = File.fromUri(
      helperPackageDirectory.uri.resolve('.dart_tool/package_config.json'),
    );

    final sourcePackageRootDirectory = Directory(
      Uri.parse(
        PackageConfigFile.loadSync(
          helperPackageConfigFile,
        ).packages.firstWhere((e) => e.name == packageName).rootUri,
      ).toFilePath(),
    ).ensureEndWithSeparator;

    final sourcePackagePubspecFile = File.fromUri(
      sourcePackageRootDirectory.uri.resolve('pubspec.yaml'),
    );
    final helperLockFile = PubspecLockFile.loadSync(helperPackageLockFile);
    final appBundleDirectory = selectAppBundleDirectory(
      packageName,
      helperLockFile,
    );
    final targetPackage = extractTargetPackageTelemetryFromLockFile(
      helperLockFile,
      packageName,
      rawConstraintOrDescriptor: switch (parsedArgs) {
        DescriptorInstallCommandParsedArguments(:final descriptor) =>
          descriptor,
        NonDescriptorInstallCommandParsedArguments(:final versionConstraint) =>
          versionConstraint,
      },
    );

    return (
      sourcePackageRootDirectory: sourcePackageRootDirectory,
      sourcePackagePubspecFile: sourcePackagePubspecFile,
      workspacePubspecFile: sourcePackagePubspecFile,
      packageConfigFile: helperPackageConfigFile,
      lockFileForBundle: helperPackageLockFile,
      appBundleDirectory: appBundleDirectory,
      isLocalPath: false,
      targetPackage: targetPackage,
    );
  }

  /// The executables that should be placed on the user's PATH when this
  /// package is installed.
  static DartBuildExecutables loadDeclaredExecutables(
    File sourcePackagePubspecFile,
    Directory sourcePackageRootDirectory,
  ) {
    final pubspecSyntax = PubspecYamlFile.loadSync(sourcePackagePubspecFile);

    final errors = pubspecSyntax.validateExecutables();
    if (errors.isNotEmpty) {
      installException(
        [
          'The pubspec.yaml contains the following errors:',
          ...errors,
        ].join('\n'),
      );
    }
    // This is a map of strings to string. Each key is the name of the command
    // that will be placed on the user's PATH. The value is the name of the
    // .dart script (without extension) in the package's `bin` directory that
    // should be run for that command. If the value is null, it defaults to the
    // key.
    final executablesSyntax = pubspecSyntax.executables;
    if (executablesSyntax == null) {
      installException('The pubspec.yaml contained no executables section.');
    }
    if (executablesSyntax.isEmpty) {
      installException(
        'The pubspec.yaml executables section contained no executables.',
      );
    }

    return [
      for (final executable in executablesSyntax.entries)
        (
          name: executable.key,
          sourceEntryPoint: sourcePackageRootDirectory.uri.resolve(
            'bin/${executable.value ?? executable.key}.dart',
          ),
        ),
    ];
  }

  static Future<void> doBuild(
    DartBuildExecutables executables,
    Directory buildDirectory,
    File helperPackageConfigFile,
    File sourcePackagePubspecFile,
    bool verbose,
    String verbosity, {
    required bool logGenerated,
  }) async {
    // TODO(https://github.com/dart-lang/native/issues/2465): Add a test for
    // user-defines in the source package pubspec.
    final buildResult = await BuildCliSubcommand.doBuild(
      executables: executables,
      enabledExperiments: [],
      outputUri: buildDirectory.uri,
      packageConfigUri: helperPackageConfigFile.uri,
      pubspecUri: sourcePackagePubspecFile.uri,
      recordUseEnabled: false,
      dataAssetsExperimentEnabled: false,
      verbose: verbose,
      verbosity: verbosity,
      logGenerated: logGenerated,
    );
    if (buildResult != 0) {
      installException('Build failed.', exitCode: buildResult);
    }
  }

  void _uniinstallAllPackageVersions(String packageName) {
    final bundles = DartInstallDirectory().allAppBundlesSync(
      packageName: packageName,
    );

    try {
      for (final bundle in bundles) {
        log.stdout('Uninstalling ${bundle.directory.path}.');
        final links = bundle.executablesOnPathSync;
        for (final link in links) {
          log.stdout('Deleting ${link.entity.path}');
          link.deleteSync();
        }
        log.stdout('Deleting ${bundle.directory.path}');
        bundle.directory.deleteSync(recursive: true);
      }
    } on PathAccessException {
      installException('Deletion failed. The application might be in use.');
    } on PathNotFoundException {
      log.stdout(
        'Bundle not found when uninstalling. '
        'Earlier installation may have failed.',
      );
      // Continue installing
    }
  }

  static AppBundleDirectory selectAppBundleDirectory(
    String packageName,
    PubspecLockFileSyntax lockFile,
  ) {
    final resolvedPackage = lockFile.packages![packageName]!;
    final source = resolvedPackage.source;

    if (source == PackageSourceSyntax.git) {
      final resolvedGitRef = GitPackageDescriptionSyntax.fromJson(
        resolvedPackage.description.json,
      ).resolvedRef;
      return DartInstallDirectory().gitAppBundle(packageName, resolvedGitRef);
    } else if (source == PackageSourceSyntax.path$) {
      return DartInstallDirectory().localAppBundle(packageName);
    } else {
      return DartInstallDirectory().hostedAppBundle(
        packageName,
        resolvedPackage.version,
      );
    }
  }

  static Future<void> createAppBundleDirectory(
    AppBundleDirectory appBundleDirectory,
    Directory buildDirectory,
    File helperPackageLockFile,
    File sourcePackagePubspecFile,
  ) async {
    if (appBundleDirectory.directory.existsSync()) {
      try {
        appBundleDirectory.directory.deleteSync(recursive: true);
      } on PathAccessException {
        installException(
          'Failed to delete: ${appBundleDirectory.directory.path}. '
          'The application might be in use.',
        );
      }
    }
    appBundleDirectory.directory.createSync(recursive: true);
    final bundleDirectory = Directory.fromUri(
      buildDirectory.uri.resolve('bundle/'),
    );
    await _renameSafe(
      bundleDirectory,
      appBundleDirectory.directory.uri.resolve('bundle/'),
    );
    await helperPackageLockFile.copy(appBundleDirectory.pubspecLock.path);
    await sourcePackagePubspecFile.copy(appBundleDirectory.pubspec.path);
  }

  /// This allows us to rename files across different filesystems.
  ///
  /// Tries to use the basic [Directory.rename] method but if that fails then
  /// fall back to copying each entity and then deleting it.
  static Future<void> _renameSafe(Directory from, Uri to) async {
    try {
      await from.rename(to.toFilePath());
    } on FileSystemException {
      // The rename failed, possibly because `from` and `to` are on different
      // filesystems. Fall back to copy and delete.
      await _renameSafeCopyAndDelete(from, to);
    }
  }

  static Future<void> _renameSafeCopyAndDelete(Directory from, Uri to) async {
    await Directory.fromUri(to).create(recursive: true);
    await for (final child in from.list()) {
      final newChildPath = to.resolve(p.relative(child.path, from: from.path));
      if (child is File) {
        await child.copy(newChildPath.toFilePath());
      } else if (child is Directory) {
        await _renameSafeCopyAndDelete(child, Uri.parse('$newChildPath/'));
      } else {
        await Link.fromUri(
          newChildPath,
        ).create(await (child as Link).resolveSymbolicLinks());
      }
      await child.delete(recursive: false);
    }
  }

  void _installExecutablesOnPath(
    DartBuildExecutables executables,
    AppBundleDirectory appBundleDirectory,
    String packageName,
    InstallCommandParsedArguments parsedArgs,
  ) {
    final errors = <String>[];
    for (final executable in executables) {
      final executableName = executable.name;
      final executableFile = appBundleDirectory.executable(executableName);
      final executableOnPath = DartInstallDirectory().bin.executable(
        executableName,
      );
      var createLink = true;

      if (executableOnPath.existsSync()) {
        final targetExecutable = executableOnPath.targetSync();
        final targetPackageName = targetExecutable.appBundle.tryPackageName;
        if (targetPackageName == null ||
            targetPackageName == packageName ||
            parsedArgs.overwrite) {
          try {
            executableOnPath.deleteSync();
          } on PathAccessException {
            installException(
              'Failed to delete: ${executableOnPath.entity.path}. '
              'The application might be in use.',
            );
          }
        } else {
          errors.add(
            'Refusing to overwrite executable $executableName from package:$targetPackageName. '
            'Pass --overwrite to override.',
          );
          createLink = false;
        }
      }
      if (createLink) {
        executableOnPath.createSync(executableFile);
        log.stdout('Installed: ${executableOnPath.entity.path}');
      }
    }
    if (errors.isNotEmpty) {
      installException(errors.join('\n'));
    }
  }

  static final _pubBinstubHeaderPattern = RegExp(
    r'^(?:#|rem)\s+This file was created by pub\b',
    multiLine: true,
  );

  static final _pubBinstubPackagePattern = RegExp(
    r'^(?:#|rem)\s+Package:\s*(\S+)',
    multiLine: true,
  );

  /// Checks whether [installedExecutables] are reachable on the user's `PATH`
  /// without being shadowed by another executable, and logs warnings if not.
  static void _suggestIfNotOnPath(List<String> installedExecutables) {
    if (installedExecutables.isEmpty) return;

    final binDir = DartInstallDirectory().bin;
    final binDirPath = binDir.directory.path;
    final displayBinDir = _displayPath(binDirPath);

    var binDirOnPath = false;
    final shadowed = <({String installed, String foundPath})>[];
    for (final installed in installedExecutables) {
      final expectedPath = binDir.executable(installed).entity.path;
      final matches = _findOnPath(installed);
      if (matches == null) return;
      if (matches.isEmpty) continue;

      bool isExpected(String match) =>
          _hasDirectory(match) && _isSameEntity(match, expectedPath);
      final isFirstExpected = isExpected(matches.first);
      if (isFirstExpected || matches.skip(1).any(isExpected)) {
        binDirOnPath = true;
      }
      if (!isFirstExpected) {
        shadowed.add((installed: installed, foundPath: matches.first));
      }
    }

    if (!binDirOnPath && !Platform.isWindows && shadowed.isNotEmpty) {
      // On POSIX `command -v` returns only the first match, so check whether
      // `binDirPath` also appears later on `PATH`. Append `/` (matching
      // `binDirPath`) so `lstat` in `identicalSync` dereferences symlinked
      // `PATH` directories.
      final pathEnv = Platform.environment['PATH'] ?? '';
      binDirOnPath = pathEnv.split(':').any((dir) {
        final candidate = dir.isEmpty
            ? './'
            : (dir.endsWith('/') ? dir : '$dir/');
        return _isSameEntity(candidate, binDirPath);
      });
    }

    final warnings = <String>[];
    for (final (:installed, :foundPath) in shadowed) {
      if (!_hasDirectory(foundPath)) {
        warnings.add(
          'Warning: The installed executable `$installed` is shadowed by a '
          'shell builtin or keyword.',
        );
        continue;
      }
      final displayFoundPath = _displayPath(foundPath);
      final displayFoundDir = _displayPath(p.dirname(foundPath));
      final pubGlobalPackage = _pubGlobalPackageFromBinstub(foundPath);
      if (pubGlobalPackage != null) {
        final orderHint = binDirOnPath
            ? '\n\nOr place $displayBinDir before $displayFoundDir on your PATH.'
            : '';
        warnings.add(
          'Warning: The installed executable `$installed` is shadowed by a '
          '`dart pub global` binstub at $displayFoundPath.\n'
          'To use the `dart install` version, deactivate the legacy global '
          'package:\n'
          '\n'
          '  dart pub global deactivate $pubGlobalPackage$orderHint',
        );
      } else {
        final orderHint = binDirOnPath
            ? '\nTo use the `dart install` version, place $displayBinDir '
                  'before $displayFoundDir on your PATH.'
            : '';
        warnings.add(
          'Warning: The installed executable `$installed` is shadowed by '
          '$displayFoundPath.$orderHint',
        );
      }
    }

    if (!binDirOnPath) {
      final hasPathShadowing = shadowed.any((s) => _hasDirectory(s.foundPath));
      if (Platform.isWindows) {
        final orderingHint = hasPathShadowing
            ? ' Make sure it appears before the shadowing directory.'
            : '';
        warnings.add(
          'Warning: Dart installs executables into '
          '$displayBinDir, which is not on your path.\n'
          "You can fix that by adding that directory to your system's "
          '"Path" environment variable.$orderingHint\n'
          'A web search for "configure windows path" will show you how.',
        );
      } else {
        final shellConfigFiles = Platform.isMacOS
            // zsh is default on mac - mention that first.
            ? '(.zshrc, .bashrc, .bash_profile, etc.)'
            : '(.bashrc, .bash_profile, .zshrc, etc.)';
        final pathExport = hasPathShadowing
            ? 'export PATH="$displayBinDir":"\$PATH"'
            : 'export PATH="\$PATH":"$displayBinDir"';
        warnings.add(
          'Warning: Dart installs executables into '
          '$displayBinDir, which is not on your path.\n'
          "You can fix that by adding this to your shell's config file "
          '$shellConfigFiles:\n'
          '\n'
          '  $pathExport\n',
        );
      }
    }

    if (warnings.isNotEmpty) {
      log.stdout(warnings.join('\n\n'));
    }
  }

  /// Resolves [executable] on `PATH`, returning `const []` if not found or
  /// `null` if the OS lookup command could not be executed.
  static List<String>? _findOnPath(String executable) {
    try {
      if (Platform.isWindows) {
        // Search strictly `PATH` (not CWD), applying `PATHEXT` automatically.
        final result = Process.runSync('where', ['\$PATH:$executable']);
        if (result.exitCode != 0) return const [];
        return LineSplitter.split(
          result.stdout as String,
        ).map((line) => line.trim()).where((line) => line.isNotEmpty).toList();
      } else {
        // The POSIX `command -v` builtin is more reliable than `which`.
        // Invoke `/bin/sh` directly (matching `Process.run(..., runInShell: true)`)
        // so minimal `PATH` values without `/bin` still work, and pass
        // `executable` as `$1` to avoid shell interpretation.
        final result = Process.runSync('/bin/sh', [
          '-c',
          r'command -v -- "$1"',
          'sh',
          executable,
        ]);
        if (result.exitCode != 0) return const [];
        final output = (result.stdout as String).trim();
        return output.isEmpty ? const [] : [output];
      }
    } on ProcessException {
      return null;
    }
  }

  static bool _hasDirectory(String path) => p.split(path).length > 1;

  static bool _isSameEntity(String path1, String path2) {
    try {
      return FileSystemEntity.identicalSync(path1, path2);
    } on FileSystemException {
      return false;
    }
  }

  static String _displayPath(String pathValue) {
    final normalized = p.normalize(pathValue);
    if (Platform.isWindows) return normalized;
    final home = Platform.environment['HOME'];
    if (home != null && home.isNotEmpty) {
      final normalizedHome = p.normalize(home);
      if (p.isWithin(normalizedHome, normalized)) {
        return p.join(r'$HOME', p.relative(normalized, from: normalizedHome));
      }
    }
    return normalized;
  }

  /// If [executablePath] is a binstub created by `dart pub global activate`,
  /// returns the activated package name; otherwise returns `null`.
  static String? _pubGlobalPackageFromBinstub(String executablePath) {
    final file = File(executablePath);
    try {
      if (!file.existsSync() || file.lengthSync() > 4096) return null;
      final contents = utf8.decode(
        file.readAsBytesSync(),
        allowMalformed: true,
      );
      if (!_pubBinstubHeaderPattern.hasMatch(contents) ||
          !contents.contains('global run')) {
        return null;
      }
      return _pubBinstubPackagePattern.firstMatch(contents)?[1];
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<int> run() async {
    final parsedArgs = _parseArguments();
    final packageName = await _findPackageName(parsedArgs);
    return await inTempDir((tempDirectory) async {
      try {
        final resolved = await resolvePackageToInstall(
          parsedArgs: parsedArgs,
          packageName: packageName,
          tempDirectory: tempDirectory,
        );
        if (resolved.targetPackage case final telemetry?) {
          onTargetPackageResolved?.call(telemetry);
        }

        final executables = loadDeclaredExecutables(
          resolved.sourcePackagePubspecFile,
          resolved.sourcePackageRootDirectory,
        );

        final buildDirectory = Directory.fromUri(
          tempDirectory.uri.resolve('build/'),
        );

        await doBuild(
          executables,
          buildDirectory,
          resolved.packageConfigFile,
          resolved.workspacePubspecFile,
          verbose,
          Verbosity.all.name,
          logGenerated: true,
        );

        _uniinstallAllPackageVersions(packageName);

        await createAppBundleDirectory(
          resolved.appBundleDirectory,
          buildDirectory,
          resolved.lockFileForBundle,
          resolved.sourcePackagePubspecFile,
        );

        _installExecutablesOnPath(
          executables,
          resolved.appBundleDirectory,
          packageName,
          parsedArgs,
        );
        _suggestIfNotOnPath([
          for (final executable in executables) executable.name,
        ]);
      } on InstallException catch (e) {
        log.stderr(e.message);
        return genericErrorExitCode;
      }

      return 0;
    });
  }

  /// Throws a [InstallException] with [message].
  ///
  /// This enables similar coding style to using [usageException]s.
  static Never installException(String message, {int? exitCode}) =>
      throw InstallException(message, exitCode: exitCode);

  static Future<T> inTempDir<T>(
    Future<T> Function(Directory tempDirectory) fun,
  ) async {
    final tempDir = await Directory.systemTemp.createTemp();
    // Deal with Windows temp folder aliases.
    final tempDirResolved = Directory.fromUri(
      Directory(await tempDir.resolveSymbolicLinks()).uri.normalizePath(),
    );
    try {
      return await fun(tempDirResolved);
    } finally {
      try {
        await tempDir.delete(recursive: true);
      } on PathAccessException {
        if (Platform.isWindows) {
          // Don't fail on Windows having files in use.
        } else {
          rethrow;
        }
      }
    }
  }
}

typedef ResolvedInstallPackage = ({
  Directory sourcePackageRootDirectory,
  File sourcePackagePubspecFile,
  File workspacePubspecFile,
  File packageConfigFile,
  File lockFileForBundle,
  AppBundleDirectory appBundleDirectory,
  bool isLocalPath,
  TargetPackageTelemetry? targetPackage,
});

sealed class InstallCommandParsedArguments {
  final bool overwrite;
  InstallCommandParsedArguments({required this.overwrite});

  /// The local directory path, if this install targets a local path package.
  String? get sourcePath => switch (this) {
    DescriptorInstallCommandParsedArguments(
      descriptor: {'path': final String path},
    ) =>
      path,
    NonDescriptorInstallCommandParsedArguments(
      sourceKind: RemoteSourceKind.path,
      :final source,
    ) =>
      source,
    _ => null,
  };
}

class DescriptorInstallCommandParsedArguments
    extends InstallCommandParsedArguments {
  final String packageName;
  final Object? descriptor;

  DescriptorInstallCommandParsedArguments({
    required this.packageName,
    required this.descriptor,
    required super.overwrite,
  });
}

class NonDescriptorInstallCommandParsedArguments
    extends InstallCommandParsedArguments {
  /// Package name, git url, or file path, depending on [sourceKind].
  final String source;
  final RemoteSourceKind sourceKind;
  final String? versionConstraint;
  final String? gitPath;
  final String? gitRef;
  final String? hostedUrl;

  NonDescriptorInstallCommandParsedArguments({
    required this.source,
    required this.sourceKind,
    required this.versionConstraint,
    required this.gitPath,
    required this.gitRef,
    required this.hostedUrl,
    required super.overwrite,
  });
}

enum RemoteSourceKind { git, hosted, path }

RemoteSourceKind _sourceKindFromArgument(String argument) {
  if (_packageNameRegExp.hasMatch(argument)) {
    return RemoteSourceKind.hosted;
  }
  final parsedUri = Uri.tryParse(argument);
  if (parsedUri != null) {
    switch (parsedUri.scheme.toLowerCase()) {
      case 'git':
      case 'http':
      case 'https':
        return RemoteSourceKind.git;
    }
  }
  final parsedGitSshUrl = GitSshUrl.tryParse(argument);
  if (parsedGitSshUrl != null) {
    return RemoteSourceKind.git;
  }

  if (argument.endsWith('.git') ||
      argument.endsWith('.git/') ||
      argument.endsWith('.git\\')) {
    return RemoteSourceKind.git;
  }
  return RemoteSourceKind.path;
}

/// A regular expression matching a Dart identifier.
///
/// This also matches a package name, since they must be Dart identifiers.
final _identifierRegExp = RegExp(r'[a-zA-Z_]\w*');

/// A regular expression matching allowed package names.
///
/// This allows dot-separated valid Dart identifiers. The dots are there for
/// compatibility with Google's internal Dart packages, but they may not be used
/// when publishing a package to pub.dev.
final _packageNameRegExp = RegExp(
  '^${_identifierRegExp.pattern}(\\.${_identifierRegExp.pattern})*\$',
);

// Expected format: git@host:owner/repository.git
class GitSshUrl {
  final String user;
  final String host;
  final String owner;
  final String repository;
  final String fullUrl;

  GitSshUrl({
    required this.user,
    required this.host,
    required this.owner,
    required this.repository,
    required this.fullUrl,
  });

  static GitSshUrl? tryParse(String url) {
    final regex = RegExp(r'^(\w+)@([^:]+):([^/]+)/(.+?)(?:\.git)?$');
    final match = regex.firstMatch(url);

    if (match == null) {
      return null;
    }

    return GitSshUrl(
      user: match[1]!,
      host: match[2]!,
      owner: match[3]!,
      repository: match[4]!,
      fullUrl: url,
    );
  }

  @override
  String toString() {
    return 'GitSshUrl(user: $user, host: $host, owner: $owner, repository: $repository, fullUrl: $fullUrl)';
  }
}

/// An exception during the installation process.
class InstallException implements Exception {
  final String message;
  final int? exitCode;

  InstallException(this.message, {this.exitCode});

  @override
  String toString() => message;
}
