// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:io';

import 'package:code_assets/code_assets.dart' hide Sanitizer;
import 'package:dart2native/dart2native.dart'
    show hasCliBundleNote, markExecutable, writeCliBundleExecutable;
import 'package:dart2native/generate.dart';
import 'package:dartdev/src/commands/compile.dart';
import 'package:dartdev/src/experiments.dart';
import 'package:dartdev/src/native_assets_bundling.dart';
import 'package:dartdev/src/native_assets_macos.dart';
import 'package:dartdev/src/progress.dart';
import 'package:dartdev/src/sdk.dart';
import 'package:dartdev/src/target.dart';
import 'package:front_end/src/api_prototype/compiler_options.dart'
    show Verbosity;
import 'package:hooks_runner/hooks_runner.dart' show BuildResult, LinkResult;
import 'package:path/path.dart' as path;
import 'package:vm/target_os.dart';

import '../core.dart';
import '../native_assets.dart';

class BuildCommand extends DartdevCommand {
  static const String cmdName = 'build';
  static const String outputOptionName = 'output';
  static const String formatOptionName = 'format';
  static const int genericErrorExitCode = 255;
  final bool recordUseEnabled;
  final bool dataAssetsExperimentEnabled;

  BuildCommand({
    bool verbose = false,
    required this.recordUseEnabled,
    required this.dataAssetsExperimentEnabled,
  }) : super(
         cmdName,
         'Build a Dart application including code assets.',
         verbose,
       ) {
    addSubcommand(
      BuildCliSubcommand(
        verbose: verbose,
        recordUseEnabled: recordUseEnabled,
        dataAssetsExperimentEnabled: dataAssetsExperimentEnabled,
      ),
    );
  }

  @override
  CommandCategory get commandCategory => CommandCategory.project;
}

/// Subcommand for `dart build cli`.
///
/// Expects [Directory.current] to contain a Dart project with a bin/ directory.
class BuildCliSubcommand extends CompileSubcommandCommand {
  final bool recordUseEnabled;

  static const String cmdName = 'cli';

  late final List<File> entryPoints;

  final bool dataAssetsExperimentEnabled;

  @override
  String get invocation {
    // We don't take rest/positional arguments, so remove '<dart entry point>'
    // (inherited from CompileSubcommandCommand) and '[arguments]' from the help.
    return super.invocation
        .replaceAll(' <dart entry point>', '')
        .replaceAll(' [arguments]', '');
  }

  // Like [invocation], there is no positional entry point, so omit the
  // 'main.dart' that the inherited examples use.
  @override
  String exampleInvocation(String arguments) => 'dart build $name $arguments';

  BuildCliSubcommand({
    bool verbose = false,
    required this.recordUseEnabled,
    required this.dataAssetsExperimentEnabled,
  }) : super(
         cmdName,
         '''Build a Dart application with a command line interface (CLI).

The resulting CLI app bundle is structured in the following manner:

bundle/
  bin/
    <executables>
  lib/
    <dynamic libraries>

Deploy the entire bundle and preserve its directory structure. Executables in
bin/ are not guaranteed to run without the other files in the bundle, even for
applications without native dependencies. The internal bundle layout can change
between SDK versions.''',
         verbose,
       ) {
    final binDirectory = Directory.fromUri(
      Directory.current.uri.resolve('bin/'),
    );

    final outputDirectoryDefault = Directory.fromUri(
      Directory.current.uri.resolve(
        'build/cli/${OS.current}_${Architecture.current}/',
      ),
    );
    entryPoints = binDirectory.existsSync()
        ? binDirectory
              .listSync()
              .whereType<File>()
              .where((e) => e.path.endsWith('dart'))
              .toList()
        : [];
    argParser
      ..addOption(
        'output',
        abbr: 'o',
        help: '''
          Write the output to <output>/bundle/.
          This can be an absolute or relative path.
          ''',
        valueHelp: 'path',
        defaultsTo: path
            .relative(outputDirectoryDefault.path, from: Directory.current.path)
            .makeFolder(),
      )
      ..addOption(
        'target',
        abbr: 't',
        help: '''The main entry-point file of the command-line application.
Must be a Dart file.
If the "--target" option is omitted, and there is a single Dart file in bin/,
then that is used instead.''',
        valueHelp: 'path',
        defaultsTo: entryPoints.length == 1
            ? path.relative(
                entryPoints.single.path,
                from: Directory.current.path,
              )
            : null,
      )
      ..addOption(
        packagesOption.flag,
        abbr: packagesOption.abbr,
        valueHelp: packagesOption.valueHelp,
        help: packagesOption.help,
      )
      ..addMultiOption(
        defineOption.flag,
        help: defineOption.help,
        abbr: defineOption.abbr,
        valueHelp: defineOption.valueHelp,
      )
      ..addFlag(
        enableAssertsOption.flag,
        negatable: false,
        help: enableAssertsOption.help,
      )
      ..addOption(
        'verbosity',
        help: 'Sets the verbosity level of the compilation.',
        valueHelp: 'level',
        defaultsTo: Verbosity.defaultValue,
        allowed: Verbosity.allowedValues,
        allowedHelp: Verbosity.allowedValuesHelp,
      )
      ..addOption(
        'depfile',
        valueHelp: 'path',
        help:
            'Path to an output file in Ninja depfile format containing a list of compilation dependencies. This is passed to the compiler to support dependency tracking in build systems.',
      )
      ..addOption(
        'target-sanitizer',
        help: 'Build with a specific target sanitizer.',
        allowed: Sanitizer.available().map((s) => s.name).toList(),
        defaultsTo: 'none',
      )
      ..addOption(
        'target-os',
        help: 'Compile to a specific target operating system.',
        allowed: TargetOS.names,
      )
      ..addOption(
        'target-arch',
        help: 'Compile to a specific target architecture.',
        allowed: Architecture.values.map((v) => v.name).toList(),
      )
      ..addOption(
        'root-package',
        help:
            'The package for which hooks are run (including its transitive '
            'dependencies). Must be provided if the entry point(s) are outside '
            'the packages in the packages argument.',
        valueHelp: 'name',
      )
      ..addExperimentalFlags(verbose: verbose);
  }

  @override
  Future<int> run() async {
    final args = argResults!;
    final sanitizer = Sanitizer.fromString(args.option('target-sanitizer'))!;
    final crossTarget = crossCompilationTarget(args);
    final targetRuntime = sdk.dartAotRuntimeFor(sanitizer: sanitizer.name);
    if (!checkArtifactExists(sdk.genKernelSnapshot) ||
        !checkArtifactExists(sdk.genSnapshot) ||
        !checkArtifactExists(targetRuntime) ||
        !checkArtifactExists(sdk.dart)) {
      return 255;
    }

    var genSnapshotBinary = sdk.genSnapshot;
    var dartAotRuntimeBinary = targetRuntime;

    if (crossTarget != null) {
      if (!CompileSubcommandCommand.supportedTargetPlatforms.contains(
        crossTarget,
      )) {
        log.stderr('Unsupported target platform $crossTarget.');
        log.stderr(
          'Supported target platforms: '
          '${CompileSubcommandCommand.supportedTargetPlatforms.join(', ')}',
        );
        return crossCompileErrorExitCode;
      }
      if (sanitizer != Sanitizer.none) {
        log.stderr('Sanitizers are not supported when cross-compiling.');
        return 255;
      }

      final targetBinaries = await resolveTargetBinaries(crossTarget);
      genSnapshotBinary = targetBinaries.genSnapshot;
      dartAotRuntimeBinary = targetBinaries.dartAotRuntime!;
    }
    // AOT compilation isn't supported on ia32. Currently, generating an
    // executable only supports AOT runtimes, so these commands are disabled.
    if (Platform.version.contains('ia32')) {
      log.stderr("'dart build' is not supported on x86 architectures.");
      return 64;
    }

    if (args.rest.isNotEmpty) {
      usageException('Unexpected arguments: ${args.rest.join(' ')}');
    }
    final target = args.option('target');

    if (target == null) {
      if (entryPoints.isEmpty) {
        log.stderr(
          "No entry point was specified. Use '--target <path>'.",
        );
      } else {
        log.stderr(
          'There are multiple possible targets in the `bin/` directory, '
          "and the target wasn't specified.",
        );
      }
      return 255;
    }
    final sourceUri = File.fromUri(
      Uri.file(target).normalizePath(),
    ).absolute.uri;
    if (!checkFile(sourceUri.toFilePath())) {
      return genericErrorExitCode;
    }

    final targetOS = crossTarget?.os ?? OS.current;
    final targetArch = crossTarget?.architecture ?? Architecture.current;
    final String outputDirString;
    if (args.wasParsed('output')) {
      outputDirString = args.option('output')!;
    } else {
      outputDirString = path.join('build', 'cli', '${targetOS}_$targetArch');
    }
    final outputUri = Uri.directory(
      outputDirString.normalizeCanonicalizePath().makeFolder(),
    );
    if (await File.fromUri(outputUri.resolve('pubspec.yaml')).exists()) {
      log.stderr("'dart build' refuses to delete your project.");
      log.stderr('Requested output directory: ${outputUri.toFilePath()}');
      return 128;
    }
    final verbosity = args.option('verbosity')!;
    final depFile = args.option('depfile');
    final enabledExperiments = args.enabledExperiments;
    final defines = args.multiOption(defineOption.flag);
    final enableAsserts = args.flag(enableAssertsOption.flag);

    Uri? packageConfigUri;
    final packages = args.option(packagesOption.flag);
    if (packages != null) {
      packageConfigUri = File(packages).absolute.uri;
    } else {
      packageConfigUri = await DartNativeAssetsBuilder.ensurePackageConfig(
        sourceUri,
      );
    }
    if (packageConfigUri == null) {
      log.stderr(
        'Error: Could not find or generate a package config mapping.',
      );
      return 255;
    }
    final pubspecUri =
        await DartNativeAssetsBuilder.findWorkspacePubspec(
          packageConfigUri,
        ) ??
        await DartNativeAssetsBuilder.findPubspec(sourceUri);
    final executableName = path.basenameWithoutExtension(sourceUri.path);

    return await doBuild(
      executables: [(name: executableName, sourceEntryPoint: sourceUri)],
      enabledExperiments: enabledExperiments,
      outputUri: outputUri,
      packageConfigUri: packageConfigUri,
      pubspecUri: pubspecUri,
      recordUseEnabled: recordUseEnabled,
      dataAssetsExperimentEnabled: dataAssetsExperimentEnabled,
      verbose: verbose,
      verbosity: verbosity,
      defines: defines,
      enableAsserts: enableAsserts,
      depFile: depFile,
      sanitizer: sanitizer,
      runPackageName: args.option('root-package'),
      target: crossTarget,
      genSnapshotPath: genSnapshotBinary,
      dartAotRuntimePath: dartAotRuntimeBinary,
    );
  }

  /// Whether the executables of a bundle for [target] are copies of (or links
  /// to) `dartaotruntime` with an enabled `.note.dart.cli` ELF note that loads
  /// `lib/libdartaot<name>.so`, instead of self-contained executables with
  /// appended snapshots.
  ///
  /// Only used when targeting Linux: ELF binaries carry no embedded code
  /// signature, whereas patching `dartaotruntime` in place on macOS
  /// (`LC_CODE_SIGNATURE`) or Windows (Authenticode) would invalidate its
  /// signature without re-signing (and macOS dynamic library load paths would
  /// also require `install_name_tool`).
  ///
  /// On Windows hosts, creating symlinks for multiple executables targeting
  /// Linux requires elevated privileges or Developer Mode, so multi-executable
  /// Linux bundles fall back to self-contained executables there. Cross-builds
  /// using an older cached `dartaotruntime` without `.note.dart.cli` also fall
  /// back to self-contained executables.
  static bool _isBusyBoxStyle(
    Target target, {
    required int executableCount,
    required String dartAotRuntimePath,
  }) =>
      target.os == OS.linux &&
      (!Platform.isWindows || executableCount <= 1) &&
      hasCliBundleNote(dartAotRuntimePath);

  /// Builds [executables] into an app bundle under [outputUri].
  ///
  /// Status output (other than errors) is suppressed when [verbosity] is
  /// `error`. If [logGenerated] is `false`, the `Generated: <path>` line
  /// printed for each built executable is omitted.
  static Future<int> doBuild({
    required DartBuildExecutables executables,
    required Uri outputUri,
    required Uri packageConfigUri,
    required Uri? pubspecUri,
    required bool recordUseEnabled,
    required bool dataAssetsExperimentEnabled,
    required List<String> enabledExperiments,
    required bool verbose,
    required String verbosity,
    bool logGenerated = true,
    List<String> defines = const [],
    bool enableAsserts = false,
    Sanitizer sanitizer = Sanitizer.none,
    String? depFile,
    String? runPackageName,
    Target? target,
    String? genSnapshotPath,
    String? dartAotRuntimePath,
  }) => withDartdevLogger(
    () async {
      final resolvedTarget = target ?? Target.current;
      final targetOS = resolvedTarget.os;
      final resolvedDartAotRuntime =
          dartAotRuntimePath ??
          sdk.dartAotRuntimeFor(sanitizer: sanitizer.name);
      final busyBoxStyle = _isBusyBoxStyle(
        resolvedTarget,
        executableCount: executables.length,
        dartAotRuntimePath: resolvedDartAotRuntime,
      );
      if (executables.length >= 2) {
        if (recordUseEnabled) {
          // Multiple entry points can lead to multiple different tree-shakings.
          // We either need to generate a new entry point that combines all entry
          // points and combine that into a single executable and have wrappers
          // around that executable. Or, we need to merge the recorded uses for
          // the various entrypoints. The former will lead to smaller bundle-size
          // overall.
          log.stderr(
            'Multiple executables together with record use is not yet supported.',
          );
          return 255;
        }
        if (depFile != null) {
          log.stderr(
            'The --depfile option is not supported with multiple targets.',
          );
          return 255;
        }
      }
      final outputDir = Directory.fromUri(outputUri);
      if (await outputDir.exists()) {
        log.stdout(
          'Deleting output directory: ${outputUri.toFilePath()}.',
        );
        try {
          await outputDir.delete(recursive: true);
        } on PathAccessException {
          log.stderr(
            'Failed to delete: ${outputUri.toFilePath()}. '
            'The application might be in use.',
          );
          return 255;
        }
      }

      // Place the bundle in a subdir so that we can potentially put debug symbols
      // next to it.
      final bundleDirectory = Directory.fromUri(outputUri.resolve('bundle/'));
      final binDirectory = Directory.fromUri(
        bundleDirectory.uri.resolve('bin/'),
      );
      final libDirectory = Directory.fromUri(
        bundleDirectory.uri.resolve('lib/'),
      );
      await binDirectory.create(recursive: true);
      await libDirectory.create(recursive: true);

      final packageConfig = await DartNativeAssetsBuilder.loadPackageConfig(
        packageConfigUri,
      );
      if (packageConfig == null) {
        return compileErrorExitCode;
      }
      String? resolvedRunPackageName = runPackageName;
      if (resolvedRunPackageName == null) {
        final entrypointPackage = packageConfig.packageOf(
          executables.first.sourceEntryPoint,
        );
        if (entrypointPackage == null) {
          log.stderr(
            "Error: The entrypoint '${executables.first.sourceEntryPoint.toFilePath()}' "
            "does not reside in any package defined in the package config at '${packageConfigUri.toFilePath()}'.",
          );
          return 255;
        }
        resolvedRunPackageName = entrypointPackage.name;

        for (final executable in executables.skip(1)) {
          final exePackage = packageConfig.packageOf(
            executable.sourceEntryPoint,
          );
          if (exePackage == null || exePackage.name != resolvedRunPackageName) {
            log.stderr(
              'Error: All entrypoints must reside in the same package. '
              "'${executable.sourceEntryPoint.toFilePath()}' does not belong to package '$resolvedRunPackageName'.",
            );
            return 255;
          }
        }
      }
      pubspecUri ??=
          await DartNativeAssetsBuilder.findWorkspacePubspec(
            packageConfigUri,
          ) ??
          await DartNativeAssetsBuilder.findPubspec(
            executables.first.sourceEntryPoint,
          );
      final runPackage = packageConfig[resolvedRunPackageName];
      final includeDevDependencies =
          runPackage == null ||
          executables.any((e) {
            final packageRoot = runPackage.root.toFilePath();
            final entryPointPath = path.canonicalize(
              e.sourceEntryPoint.toFilePath(),
            );
            final inBin = path.isWithin(
              path.canonicalize(path.join(packageRoot, 'bin')),
              entryPointPath,
            );
            final inLib = path.isWithin(
              path.canonicalize(path.join(packageRoot, 'lib')),
              entryPointPath,
            );
            return !inBin && !inLib;
          });
      final builder = DartNativeAssetsBuilder(
        pubspecUri: pubspecUri,
        packageConfigUri: packageConfigUri,
        packageConfig: packageConfig,
        runPackageName: resolvedRunPackageName,
        includeDevDependencies: includeDevDependencies,
        verbose: verbose,
        dataAssetsExperimentEnabled: dataAssetsExperimentEnabled,
        sanitizer: sanitizer,
        target: target,
      );
      BuildResult? buildResult;
      final hasHooks = await builder.hasHooks();
      if (hasHooks) {
        buildResult = await progress(
          'Running build hooks',
          builder.buildNativeAssetsAOT,
        );
        if (buildResult == null) {
          log.stderr('Running build hooks failed.');
          return 255;
        }
      }

      final tempDir = Directory.systemTemp.createTempSync();
      try {
        var first = true;
        Uri? nativeAssetsYamlUri;
        LinkResult? linkResult;
        for (final e in executables) {
          String? recordedUsagesPath;
          if (recordUseEnabled) {
            // Enable concurrently running `dart build cli`. Don't store file in
            // .dart_tool/.
            recordedUsagesPath = path.join(
              tempDir.path,
              'recorded_usages.json',
            );
          }
          final outputExeUri = binDirectory.uri.resolve(
            targetOS.executableFileName(e.name),
          );
          final outputSnapshotUri = busyBoxStyle
              ? libDirectory.uri.resolve(_linuxAotSnapshotFileName(e.name))
              : null;
          final generator = KernelGenerator(
            genSnapshot: genSnapshotPath ?? sdk.genSnapshot,
            targetDartAotRuntime: resolvedDartAotRuntime,
            kind: busyBoxStyle ? Kind.aot : Kind.exe,
            sourceFile: e.sourceEntryPoint.toFilePath(),
            outputFile: (outputSnapshotUri ?? outputExeUri).toFilePath(),
            verbose: verbose,
            verbosity: verbosity,
            defines: [...sanitizer.defines, ...defines],
            packages: packageConfigUri.toFilePath(),
            targetOS: targetOS,
            enableExperiment: enabledExperiments.join(','),
            enableAsserts: enableAsserts,
            tempDir: tempDir,
            depFile: depFile,
            logger: log,
          );

          final snapshotGenerator = await progress(
            'Compiling ${e.name}',
            () => generator.generate(
              recordedUsagesFile: recordedUsagesPath,
            ),
          );

          if (first) {
            // Multiple executables are only supported with recorded uses
            // disabled, so don't re-invoke link hooks.
            if (hasHooks) {
              final entryPoints = executables
                  .map((e) => e.sourceEntryPoint)
                  .toList();
              linkResult = await progress(
                'Running link hooks',
                () => builder.linkNativeAssetsAOT(
                  recordedUsagesPath: recordedUsagesPath,
                  entryPoints: entryPoints,
                  buildResult: buildResult!,
                ),
              );
              if (linkResult == null) {
                log.stderr('Running link hooks failed.');
                return 255;
              }
            }
          }

          final allAssets = [
            if (hasHooks) ...[
              ...buildResult!.encodedAssets,
              ...linkResult!.encodedAssets,
            ],
          ];

          final staticAssets = allAssets
              .where((e) => e.isCodeAsset)
              .map(CodeAsset.fromEncoded)
              .where((e) => e.linkMode == StaticLinking());
          if (staticAssets.isNotEmpty) {
            log.stderr(
              "'dart build' does not yet support CodeAssets with static linking.\n"
              'Use linkMode as dynamic library instead.',
            );
            return 255;
          }

          if (allAssets.isNotEmpty && first) {
            // Without tree-shaking, the assets after linking must be identical
            // for all entry points.
            final kernelAssets = await bundleNativeAssets(
              allAssets,
              builder.target,
              binDirectory.uri,
              relocatable: true,
              verbose: verbose,
            );
            nativeAssetsYamlUri = await writeNativeAssetsYaml(
              kernelAssets,
              tempDir.uri,
            );
          }

          final outputPath = await progress(
            'Generating snapshot for ${e.name}',
            () => snapshotGenerator.generate(
              nativeAssets: nativeAssetsYamlUri?.toFilePath(),
              extraOptions: [
                ...sanitizer.genSnapshotFlags,
              ],
            ),
          );

          if (logGenerated) {
            log.stdout('Generated: $outputPath');
          }

          if (busyBoxStyle) {
            if (first) {
              await writeCliBundleExecutable(
                resolvedDartAotRuntime,
                outputExeUri.toFilePath(),
                fallbackSnapshotRelativePath: executables.length == 1
                    ? '../lib/${_linuxAotSnapshotFileName(e.name)}'
                    : null,
              );
              if (Platform.isLinux || Platform.isMacOS) {
                await markExecutable(outputExeUri.toFilePath());
              }
            } else {
              await Link.fromUri(
                outputExeUri,
              ).create(targetOS.executableFileName(executables.first.name));
            }
          } else if (targetOS == OS.macOS) {
            // The dylibs are opened with a relative path to the executable.
            // MacOS prevents opening dylibs that are not on the include path.
            await rewriteInstallPath(outputExeUri);
          }
          first = false;
        }
      } finally {
        await tempDir.delete(recursive: true);
      }
      return 0;
    },
    output: verbosity == Verbosity.error.name ? ProgressOutput.none : null,
  );
}

extension on String {
  String normalizeCanonicalizePath() => path.canonicalize(path.normalize(this));
  String makeFolder() => endsWith('\\') || endsWith('/') ? this : '$this/';
}

/// The executables to build in a `dart build cli` app bundle.
///
/// All entry points must be in the same package.
///
/// The names are typically taken from the `executables` section of the
/// `pubspec.yaml` file.
///
/// Recorded usages and multiple executables are not supported yet.
typedef DartBuildExecutables = List<({String name, Uri sourceEntryPoint})>;

String _linuxAotSnapshotFileName(String executableName) =>
    'libdartaot$executableName.so';
