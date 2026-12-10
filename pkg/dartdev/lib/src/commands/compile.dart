// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:io';

import 'package:args/args.dart';
import 'package:code_assets/code_assets.dart' show Architecture, OS;
import 'package:dart2native/generate.dart';
import 'package:dartdev/src/target.dart';
import 'package:dartdev/src/unified_analytics.dart';
import 'package:front_end/src/api_prototype/compiler_options.dart'
    show Verbosity;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:vm/target_os.dart';

import '../core.dart';
import '../experiments.dart';
import '../native_assets.dart';
import '../sdk.dart';
import '../sdk_cache.dart';
import '../utils.dart';
import '../vm_interop_handler.dart';

const int genericErrorExitCode = 255;
const int compileErrorExitCode = 254;
const int crossCompileErrorExitCode = 128;

class Option {
  final String flag;
  final String help;
  final String? abbr;
  final String? defaultsTo;
  final bool? flagDefaultsTo;
  final String? valueHelp;
  final List<String>? allowed;
  final Map<String, String>? allowedHelp;

  const Option({
    required this.flag,
    required this.help,
    this.abbr,
    this.defaultsTo,
    this.flagDefaultsTo,
    this.valueHelp,
    this.allowed,
    this.allowedHelp,
  });
}

enum Sanitizer {
  none('none', [], []),
  asan('asan', ['dart.vm.asan=true'], ['--target_address_sanitizer']),
  msan('msan', ['dart.vm.msan=true'], ['--target_memory_sanitizer']),
  tsan('tsan', ['dart.vm.tsan=true'], ['--target_thread_sanitizer']);

  final String name;
  final List<String> defines;
  final List<String> genSnapshotFlags;
  const Sanitizer(this.name, this.defines, this.genSnapshotFlags);

  static Sanitizer? fromString(String? s) {
    if (s == null) {
      return none;
    }
    for (final sanitizer in values) {
      if (sanitizer.name == s) return sanitizer;
    }
    return null;
  }

  static List<Sanitizer> available() {
    final v = Platform.version;
    if (v.contains('"linux_x64"') || v.contains('"linux_arm64"')) {
      return [none, asan, msan, tsan];
    } else if (v.contains('"linux_riscv64"')) {
      return [none, asan, tsan];
    }
    return [none];
  }
}

bool checkFile(String sourcePath) {
  if (!FileSystemEntity.isFileSync(sourcePath)) {
    log.stderr('"$sourcePath" file not found.');
    return false;
  }
  return true;
}

/// Checks to see if [destPath] is a file path that can be written to.
bool checkFileWriteable(String destPath) {
  final file = File(destPath);
  final exists = file.existsSync();
  try {
    file.writeAsStringSync('', mode: FileMode.append, flush: true);
    // Don't leave empty files around.
    if (!exists) {
      file.deleteSync();
    }
    return true;
  } on FileSystemException {
    return false;
  }
}

class CompileJSCommand extends CompileSubcommandCommand {
  static const String cmdName = 'js';

  /// Accept all flags so we can delegate arg parsing to dart2js internally.
  @override
  final ArgParser argParser = ArgParser.allowAnything();

  CompileJSCommand({bool verbose = false})
    : super(cmdName, 'Compile Dart to JavaScript.', verbose);

  @override
  String get invocation => '${super.invocation} <dart entry point>';

  @override
  bool get isAot => true;

  @override
  FutureOr<int> run() async {
    if (!checkArtifactExists(sdk.librariesJson, warnIfBuildRoot: true)) {
      return genericErrorExitCode;
    }
    final args = argResults!;
    final recordUseRequested = args.rest.any(
      (e) =>
          e == '--${recordedUsesOption.flag}' ||
          e.startsWith('--${recordedUsesOption.flag}='),
    );

    if (recordUseRequested) {
      if (!recordUseEnabled(args.enabledExperiments)) {
        usageException(
          'The --${recordedUsesOption.flag} option requires the '
          '--enable-experiment=record-use experiment.',
        );
      }
    }
    var snapshot = sdk.dart2jsAotSnapshot;
    if (!checkArtifactExists(snapshot, logError: false)) {
      log.stderr('Error: JS compilation failed');
      log.stderr('Unable to find $snapshot');
      return compileErrorExitCode;
    }
    final dart2jsCommand = [
      '--libraries-spec=${sdk.librariesJson}',
      '--cfe-invocation-modes=compile',
      '--invoker=dart_cli',
      // Add the remaining arguments.
      if (args.rest.isNotEmpty) ...args.rest.sublist(0),
    ];
    try {
      VmInteropHandler.run(
        snapshot,
        dart2jsCommand,
        packageConfigOverride: null,
        useExecProcess: false,
      );
      return 0;
    } catch (e, st) {
      log.stderr('Error: JS compilation failed');
      log.stderr(e.toString());
      if (verbose) {
        log.stderr(st.toString());
      }
      return compileErrorExitCode;
    }
  }
}

class CompileDDCCommand extends CompileSubcommandCommand {
  static const String cmdName = 'js-dev';

  /// Accept all flags so we can delegate arg parsing to ddc internally.
  @override
  final ArgParser argParser = ArgParser.allowAnything();

  // This command is an internal developer command used by tools and is
  // hidden in the help message.
  CompileDDCCommand({bool verbose = false})
    : super(
        cmdName,
        'Compile Dart to JavaScript using ddc.',
        verbose,
        hidden: true,
      );

  @override
  String get invocation => '${super.invocation} <dart entry point>';

  @override
  FutureOr<int> run() async {
    if (!checkArtifactExists(sdk.librariesJson, warnIfBuildRoot: true)) {
      return genericErrorExitCode;
    }
    final args = argResults!;
    var snapshot = sdk.ddcAotSnapshot;
    if (!checkArtifactExists(snapshot, logError: false)) {
      log.stderr('Error: JS compilation failed');
      log.stderr('Unable to find $snapshot');
      return compileErrorExitCode;
    }
    final ddcCommand = <String>[
      // Add the remaining arguments.
      if (args.rest.isNotEmpty) ...args.rest.sublist(0),
    ];
    try {
      VmInteropHandler.run(
        snapshot,
        ddcCommand,
        packageConfigOverride: null,
        useExecProcess: false,
      );
      return 0;
    } catch (e, st) {
      log.stderr('Error: JS compilation failed');
      log.stderr(e.toString());
      if (verbose) {
        log.stderr(st.toString());
      }
      return compileErrorExitCode;
    }
  }
}

class CompileKernelSnapshotCommand extends CompileSubcommandCommand {
  static const commandName = 'kernel';
  static const help =
      'Compile Dart to a kernel snapshot.\n'
      'To run the snapshot use: dart run <kernel file>';

  CompileKernelSnapshotCommand({bool verbose = false})
    : super(commandName, help, verbose) {
    argParser
      ..addOption(
        outputFileOption.flag,
        help: outputFileOption.help,
        abbr: outputFileOption.abbr,
      )
      ..addOption(
        verbosityOption.flag,
        help: verbosityOption.help,
        abbr: verbosityOption.abbr,
        defaultsTo: verbosityOption.defaultsTo,
        allowed: verbosityOption.allowed,
        allowedHelp: verbosityOption.allowedHelp,
      )
      ..addOption(
        packagesOption.flag,
        abbr: packagesOption.abbr,
        valueHelp: packagesOption.valueHelp,
        help: packagesOption.help,
      )
      ..addFlag(
        'link-platform',
        help:
            'Includes the platform kernel in the resulting kernel file. '
            "Required for use with 'dart compile exe' or 'dart compile aot-snapshot'.",
        defaultsTo: true,
      )
      ..addFlag(
        'embed-sources',
        help: 'Embed source files in the generated kernel component.',
        defaultsTo: true,
      )
      ..addMultiOption(
        defineOption.flag,
        help: defineOption.help,
        abbr: defineOption.abbr,
        valueHelp: defineOption.valueHelp,
      )
      ..addFlag(
        soundNullSafetyOption.flag,
        help: soundNullSafetyOption.help,
        defaultsTo: soundNullSafetyOption.flagDefaultsTo,
        hide: true,
      )
      ..addOption(
        'depfile',
        valueHelp: 'path',
        help:
            'Path to an output file in Ninja depfile format containing a list of compilation dependencies. This is passed to the compiler to support dependency tracking in build systems.',
      )
      ..addMultiOption(
        'extra-gen-kernel-options',
        help: 'Pass additional options to gen_kernel.',
        hide: true,
        valueHelp: 'opt1,opt2,...',
      )
      ..addExperimentalFlags(verbose: verbose);
  }

  @override
  FutureOr<int> run() async {
    final args = argResults!;
    if (args.rest.isEmpty) {
      // This throws.
      usageException('Missing Dart entry point.');
    } else if (args.rest.length > 1) {
      usageException('Unexpected arguments after Dart entry point.');
    }

    final String sourcePath = args.rest[0];
    if (!checkFile(sourcePath)) {
      return genericErrorExitCode;
    }

    // Determine output file name.
    String? outputFile = args.option(outputFileOption.flag);
    if (outputFile == null) {
      final inputWithoutDart = sourcePath.endsWith('.dart')
          ? sourcePath.substring(0, sourcePath.length - 5)
          : sourcePath;
      outputFile = '$inputWithoutDart.dill';
    }

    log.stdout('Compiling $sourcePath to kernel file $outputFile.');

    if (!checkFileWriteable(outputFile)) {
      log.stderr('Unable to open file $outputFile for writing snapshot.');
      return genericErrorExitCode;
    }

    final bool soundNullSafety = args.flag('sound-null-safety');
    if (!soundNullSafety) {
      log.stdout(
        'Error: the flag --no-sound-null-safety is not supported in Dart 3.',
      );
      return compileErrorExitCode;
    }

    try {
      await generateKernel(
        sourceFile: sourcePath,
        outputFile: outputFile,
        defines: args.multiOption('define'),
        packages: args.option('packages'),
        enableExperiment: args.enabledExperiments.join(','),
        linkPlatform: args.flag('link-platform'),
        depFile: args.option('depfile'),
        extraOptions: args.multiOption('extra-gen-kernel-options'),
        embedSources: args.flag('embed-sources'),
        verbose: verbose,
        verbosity: args.option('verbosity')!,
        logger: log,
      );
      return 0;
    } catch (e, st) {
      log.stderr(e.toString());
      if (verbose) {
        log.stderr(st.toString());
      }
      return compileErrorExitCode;
    }
  }
}

class CompileJitSnapshotCommand extends CompileSubcommandCommand {
  static const help =
      'Compile Dart to a JIT snapshot.\n'
      'The executable will be run once to snapshot a warm JIT.\n'
      'To run the snapshot use: dart run <JIT file>';

  CompileJitSnapshotCommand({bool verbose = false})
    : super('jit-snapshot', help, verbose) {
    argParser
      ..addOption(
        outputFileOption.flag,
        help: outputFileOption.help,
        abbr: outputFileOption.abbr,
      )
      ..addOption(
        verbosityOption.flag,
        help: verbosityOption.help,
        abbr: verbosityOption.abbr,
        defaultsTo: verbosityOption.defaultsTo,
        allowed: verbosityOption.allowed,
        allowedHelp: verbosityOption.allowedHelp,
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
      ..addFlag(
        soundNullSafetyOption.flag,
        help: soundNullSafetyOption.help,
        defaultsTo: soundNullSafetyOption.flagDefaultsTo,
        hide: true,
      )
      ..addOption(
        'depfile',
        valueHelp: 'path',
        help:
            'Path to an output file in Ninja depfile format containing a list of compilation dependencies. This is passed to the compiler to support dependency tracking in build systems.',
      )
      ..addExperimentalFlags(verbose: verbose);
  }

  @override
  String get invocation =>
      '${super.invocation} <dart entry point> [<training arguments>]';

  @override
  ArgParser createArgParser() {
    return ArgParser(
      // Don't parse the training arguments for JIT snapshots.
      allowTrailingOptions: false,
      usageLineLength: dartdevUsageLineLength,
    );
  }

  @override
  FutureOr<int> run() async {
    final args = argResults!;
    if (args.rest.isEmpty) {
      // This throws.
      usageException('Missing Dart entry point.');
    }

    final String sourcePath = args.rest[0];
    if (!checkFile(sourcePath)) {
      return genericErrorExitCode;
    }

    // Determine output file name.
    String? outputFile = args.option(outputFileOption.flag);
    if (outputFile == null) {
      final inputWithoutDart = sourcePath.endsWith('.dart')
          ? sourcePath.substring(0, sourcePath.length - 5)
          : sourcePath;
      outputFile = '$inputWithoutDart.jit';
    }

    if (!checkFileWriteable(outputFile)) {
      log.stderr('Unable to open file $outputFile for writing snapshot.');
      return genericErrorExitCode;
    }

    final enabledExperiments = args.enabledExperiments;
    final defines = args.multiOption(defineOption.flag);
    final enableAsserts = args.flag(enableAssertsOption.flag);
    final String? depfile = args.option('depfile');

    // Build arguments.
    final buildArgs = <String>[];
    buildArgs.add('--snapshot-kind=app-jit');
    buildArgs.add('--snapshot=${path.canonicalize(outputFile)}');

    final bool soundNullSafety = args.flag('sound-null-safety');
    if (!soundNullSafety) {
      log.stdout(
        'Error: the flag --no-sound-null-safety is not supported in Dart 3.',
      );
      return compileErrorExitCode;
    }

    final String? packages = args.option(packagesOption.flag);
    if (packages != null) {
      buildArgs.add('--packages=$packages');
    }

    final String verbosity = args.option(verbosityOption.flag)!;
    buildArgs.add('--verbosity=$verbosity');

    if (enabledExperiments.isNotEmpty) {
      buildArgs.add("--enable-experiment=${enabledExperiments.join(',')}");
    }
    if (verbose) {
      buildArgs.add('-v');
    }
    for (final define in defines) {
      buildArgs.add('-D$define');
    }

    if (enableAsserts) {
      buildArgs.add('--${enableAssertsOption.flag}');
    }

    if (depfile != null) {
      buildArgs.add('--depfile=$depfile');
      final canonicalizedOutput = path.canonicalize(outputFile);
      final escapedOutputFile = canonicalizedOutput
          .replaceAll('\\', '\\\\')
          .replaceAll(' ', '\\ ');
      buildArgs.add('--depfile-output-filename=$escapedOutputFile');
    }

    buildArgs.add(path.canonicalize(sourcePath));

    // Add the training arguments.
    if (args.rest.length > 1) {
      buildArgs.addAll(args.rest.sublist(1));
    }

    log.stdout('Compiling $sourcePath to jit-snapshot file $outputFile.');
    // TODO(bkonyi): perform compilation in same process.
    return await runProcess([sdk.dartvm, ...buildArgs]);
  }
}

class CompileNativeCommand extends CompileSubcommandCommand {
  static const String exeCmdName = 'exe';
  static const String aotSnapshotCmdName = 'aot-snapshot';

  final String commandName;
  final Kind format;
  final String help;
  final bool nativeAssetsExperimentEnabled;

  CompileNativeCommand({
    required this.commandName,
    required this.format,
    required this.help,
    bool verbose = false,
    this.nativeAssetsExperimentEnabled = false,
  }) : super(commandName, 'Compile Dart $help', verbose) {
    argParser
      ..addOption(
        outputFileOption.flag,
        help: outputFileOption.help,
        abbr: outputFileOption.abbr,
      )
      ..addOption(
        verbosityOption.flag,
        help: verbosityOption.help,
        abbr: verbosityOption.abbr,
        defaultsTo: verbosityOption.defaultsTo,
        allowed: verbosityOption.allowed,
        allowedHelp: verbosityOption.allowedHelp,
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
        packagesOption.flag,
        abbr: packagesOption.abbr,
        valueHelp: packagesOption.valueHelp,
        help: packagesOption.help,
      )
      ..addFlag(
        soundNullSafetyOption.flag,
        help: soundNullSafetyOption.help,
        defaultsTo: soundNullSafetyOption.flagDefaultsTo,
        hide: true,
      )
      ..addOption(
        'save-debugging-info',
        abbr: 'S',
        valueHelp: 'path',
        help: '''
Remove debugging information from the output and save it separately to the specified file.
<path> can be relative or absolute.''',
      )
      ..addOption(
        'depfile',
        valueHelp: 'path',
        help:
            'Path to an output file in Ninja depfile format containing a list of compilation dependencies. This is passed to the compiler to support dependency tracking in build systems.',
      )
      ..addOption(
        recordedUsesOption.flag,
        help: recordedUsesOption.help,
        valueHelp: recordedUsesOption.valueHelp,
        hide: !verbose,
      )
      ..addMultiOption(
        'extra-gen-snapshot-options',
        help: 'Pass additional options to gen_snapshot.',
        hide: true,
        valueHelp: 'opt1,opt2,...',
      )
      ..addMultiOption(
        'extra-gen-kernel-options',
        help: 'Pass additional options to gen_kernel.',
        hide: true,
        valueHelp: 'opt1,opt2,...',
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
        'target-sanitizer',
        help:
            'Compile to a specific target sanitizer. Sanitizers are not offered with single-file executables because the sanitizers cannot symbolize embedded snapshots.',
        allowed: availableSanitizers(),
      )
      ..addExperimentalFlags(verbose: verbose);
  }

  List<String> availableSanitizers() {
    // Native tools are not able to symbolize the embedded snapshot in
    // single-file executables. For the sanitizers, getting natively symbolized
    // reports is the whole point, so don't provide single-file executables and
    // make users explicitly pass the snapshot to the AOT runtime.
    if (commandName != aotSnapshotCmdName) {
      return ['none'];
    }
    return Sanitizer.available().map((s) => s.name).toList();
  }

  @override
  String get invocation => '${super.invocation} <dart entry point>';

  @override
  FutureOr<int> run() async {
    // AOT compilation isn't supported on ia32. Currently, generating an
    // executable only supports AOT runtimes, so these commands are disabled.
    if (Platform.version.contains('ia32')) {
      log.stderr(
        "'dart compile $commandName' is not supported on x86 architectures.",
      );
      return 64;
    }
    // Kernel is always generated using the host's dartaotruntime and
    // gen_kernel_aot.dart.snapshot, even during cross compilation.
    if (!checkArtifactExists(sdk.genKernelSnapshot) ||
        !checkArtifactExists(sdk.dartAotRuntime) ||
        !checkArtifactExists(sdk.genSnapshot)) {
      return 255;
    }
    final args = argResults!;
    handleRecordedUses(args);

    // We expect a single rest argument; the dart entry point.
    if (args.rest.length != 1) {
      // This throws.
      usageException('Missing Dart entry point.');
    }
    final String sourcePath = args.rest[0];
    if (!checkFile(sourcePath)) {
      return genericErrorExitCode;
    }

    if (!args.flag('sound-null-safety')) {
      log.stdout(
        'Error: the flag --no-sound-null-safety is not supported in Dart 3.',
      );
      return compileErrorExitCode;
    }

    var genSnapshotBinary = sdk.genSnapshot;
    var dartAotRuntimeBinary = sdk.dartAotRuntime;

    final target = crossCompilationTarget(args);
    final supportedTargets = CompileSubcommandCommand.supportedTargetPlatforms;
    if (target != null) {
      if (!supportedTargets.contains(target)) {
        log.stderr('Unsupported target platform $target.');
        log.stderr(
          'Supported target platforms: '
          '${supportedTargets.join(', ')}',
        );
        return crossCompileErrorExitCode;
      }

      final targetBinaries = await resolveTargetBinaries(
        target,
        includeDartAotRuntime: format == Kind.exe,
      );
      genSnapshotBinary = targetBinaries.genSnapshot;
      dartAotRuntimeBinary =
          targetBinaries.dartAotRuntime ?? dartAotRuntimeBinary;
    }

    final sourceUri = File(sourcePath).absolute.uri;
    final baseUri = sourceUri.resolve('.');
    final packageConfigUri = await DartNativeAssetsBuilder.ensurePackageConfig(
      baseUri,
    );
    if (packageConfigUri != null) {
      final packageConfig = await DartNativeAssetsBuilder.loadPackageConfig(
        packageConfigUri,
      );
      if (packageConfig == null) {
        return compileErrorExitCode;
      }
      final package = packageConfig.packageOf(sourceUri);
      if (package != null) {
        final runPackageName = package.name;
        final pubspecUri = await DartNativeAssetsBuilder.findWorkspacePubspec(
          packageConfigUri,
        );
        final builder = DartNativeAssetsBuilder(
          pubspecUri: pubspecUri,
          packageConfigUri: packageConfigUri,
          packageConfig: packageConfig,
          runPackageName: runPackageName,
          includeDevDependencies: false,
          dataAssetsExperimentEnabled: false,
          verbose: verbose,
          target: target,
        );

        final packageRoot = package.root.toFilePath();
        final isBinScript = path.isWithin(
          path.canonicalize(path.join(packageRoot, 'bin')),
          path.canonicalize(sourcePath),
        );
        if (isBinScript) {
          if (!nativeAssetsExperimentEnabled) {
            if (await builder.warnOnNativeAssets()) {
              return 255;
            }
          } else if (await builder.hasHooks()) {
            final packages = (await builder.packagesWithBuildHooks()).join(
              ', ',
            );
            log.stderr(
              "'dart compile' does not support build hooks, use 'dart build' instead.\n"
              'Packages with build hooks: $packages.',
            );
            return 255;
          }
        }
      }
    }

    final tempDir = Directory.systemTemp.createTempSync();
    try {
      final sanitizer = Sanitizer.fromString(args.option('target-sanitizer'))!;
      final verbosity = args.option('verbosity')!;
      final kernelGenerator = KernelGenerator(
        genSnapshot: genSnapshotBinary,
        targetDartAotRuntime: dartAotRuntimeBinary,
        kind: format,
        sourceFile: sourcePath,
        outputFile: args.option('output'),
        defines: [...sanitizer.defines, ...args.multiOption(defineOption.flag)],
        packages: args.option('packages'),
        enableExperiment: args.enabledExperiments.join(','),
        enableAsserts: args.flag(enableAssertsOption.flag),
        debugFile: args.option('save-debugging-info'),
        verbose: verbose,
        verbosity: verbosity,
        targetOS: target?.os ?? OS.current,
        tempDir: tempDir,
        depFile: args.option('depfile'),
        logger: log,
      );
      final snapshotGenerator = await kernelGenerator.generate(
        recordedUsagesFile: args.option(recordedUsesOption.flag),
        extraOptions: args.multiOption('extra-gen-kernel-options'),
      );
      final outputPath = await snapshotGenerator.generate(
        extraOptions: [
          ...sanitizer.genSnapshotFlags,
          ...args.multiOption('extra-gen-snapshot-options'),
        ],
      );
      if (verbosity != Verbosity.error.name) {
        log.stdout('Generated: $outputPath');
      }
      return 0;
    } catch (e, st) {
      log.stderr('Error: AOT compilation failed');
      log.stderr(e.toString());
      if (verbose) {
        log.stderr(st.toString());
      }
      return compileErrorExitCode;
    } finally {
      await tempDir.delete(recursive: true);
    }
  }

  @override
  bool get isAot => true;
}

class CompileWasmCommand extends CompileSubcommandCommand {
  static const String commandName = 'wasm';
  static const String help = 'Compile Dart to a WebAssembly/WasmGC module.';

  @override
  bool get isAot => true;

  CompileWasmCommand({bool verbose = false})
    : super(commandName, help, verbose) {
    argParser
      ..addOption(
        outputFileOption.flag,
        help: outputFileOption.help,
        abbr: outputFileOption.abbr,
      )
      ..addFlag(
        'minify',
        negatable: true,
        help:
            'Minify names that are needed at runtime (such as class names). '
            'Affects e.g. `<obj>.runtimeType.toString()`). If passed, this '
            'takes precedence over the optimization-level option.',
        hide: !verbose,
      )
      ..addFlag(
        'strip-wasm',
        defaultsTo: true,
        negatable: true,
        help:
            'Whether to strip the resulting wasm file of static symbol names.',
        hide: !verbose,
      )
      ..addFlag(
        'print-wasm',
        help: 'Print human-readable wasm debug output',
        hide: !verbose,
        negatable: false,
      )
      ..addFlag(
        'print-kernel',
        help: 'Print human-readable Dart kernel debug output',
        hide: !verbose,
        negatable: false,
      )
      ..addFlag(
        'verbose',
        abbr: 'v',
        help: 'Print debug output during compilation',
        negatable: false,
      )
      ..addFlag(
        enableAssertsOption.flag,
        negatable: false,
        help: enableAssertsOption.help,
      )
      ..addFlag(
        'standalone',
        help:
            'Compile to a WebAssembly module without JavaScript interop. '
            'Dart-specific host imports are necessary to load these modules.',
        negatable: false,
        hide: !verbose,
      )
      ..addOption(
        'shared-memory',
        help:
            'Import a shared memory buffer.'
            ' The max number of pages must be passed.',
        valueHelp: 'page count',
        hide: !verbose,
      )
      ..addMultiOption(
        'phases',
        help:
            'Specifies which phases of the dart2wasm compiler to run. Each '
            'phase will emit a partial result that is then the input to the '
            'next phase.',
        allowed: ['cfe', 'tfa', 'codegen', 'opt'],
        defaultsTo: ['cfe', 'tfa', 'codegen', 'opt'],
        hide: !verbose,
        splitCommas: true,
      )
      ..addMultiOption(
        'extra-compiler-option',
        abbr: 'E',
        help: 'An extra option to pass to the dart2wasm compiler.',
        hide: !verbose,
        splitCommas: false,
      )
      ..addOption(
        'optimization-level',
        abbr: 'O',
        help:
            'Controls optimizations that can help reduce code-size and '
            'improve performance of the generated code.',
        allowed: ['0', '1', '2', '3', '4'],
        defaultsTo: '1',
        valueHelp: 'level',
        hide: !verbose,
      )
      ..addFlag(
        'source-maps',
        help: 'Generate a source map file.',
        defaultsTo: true,
      )
      ..addFlag(
        'enable-deferred-loading',
        help:
            'Emit multiple modules based on the Dart program\'s deferred '
            'import graph.',
        hide: !verbose,
        defaultsTo: false,
      )
      ..addOption(
        packagesOption.flag,
        abbr: packagesOption.abbr,
        valueHelp: packagesOption.valueHelp,
        help: packagesOption.help,
        hide: !verbose,
      )
      ..addMultiOption(
        defineOption.flag,
        help: defineOption.help,
        abbr: defineOption.abbr,
        valueHelp: defineOption.valueHelp,
        splitCommas: false,
      )
      ..addOption(
        recordedUsesOption.flag,
        help: recordedUsesOption.help,
        valueHelp: recordedUsesOption.valueHelp,
        hide: !verbose,
      )
      ..addOption(
        'depfile',
        valueHelp: 'path',
        help:
            'Path to an output file in Ninja depfile format containing a list of compilation dependencies. This is passed to the compiler to support dependency tracking in build systems.',
      )
      ..addExperimentalFlags(verbose: verbose);
  }

  @override
  String get invocation => '${super.invocation} <dart entry point>';

  @override
  FutureOr<int> run() async {
    final args = argResults!;
    handleRecordedUses(args);
    final verbose = this.verbose || args.flag('verbose');

    if (!checkArtifactExists(sdk.wasmPlatformDill, warnIfBuildRoot: true) ||
        !checkArtifactExists(sdk.dartAotRuntime) ||
        !checkArtifactExists(sdk.dart2wasmSnapshot)) {
      return 255;
    }

    // We expect a single rest argument; the dart entry point.
    if (args.rest.length != 1) {
      // This throws.
      usageException('Missing Dart entry point.');
    }
    final String sourcePath = args.rest[0];
    final extraCompilerOptions = args.multiOption('extra-compiler-option');
    final isMultiRoot = extraCompilerOptions.any(
      (e) => e.contains('multi-root'),
    );

    // If we know the source file doesn't exist, we want to abort early with an
    // obvious error message. We can't resolve the actual path here if the input
    // is an URI, so we skip that check in that case.
    final sourceIsPath =
        !isMultiRoot || Uri.tryParse(sourcePath)?.hasScheme == false;
    if (sourceIsPath && !checkFile(sourcePath)) {
      return genericErrorExitCode;
    }

    // Determine output file name.
    String? outputFile = args.option(outputFileOption.flag);
    if (outputFile == null) {
      final inputWithoutDart = sourcePath.endsWith('.dart')
          ? sourcePath.substring(0, sourcePath.length - 5)
          : sourcePath;
      outputFile = '$inputWithoutDart.wasm';
    }

    final outputFileBasename = path.withoutExtension(outputFile);

    final packages = args.option(packagesOption.flag);
    final defines = args.multiOption(defineOption.flag);
    final depfile = args.option('depfile');

    int? maxPages;
    if (args.option('shared-memory') != null) {
      maxPages = int.tryParse(args.option('shared-memory')!);
      if (maxPages == null) {
        usageException(
          'Error: The --shared-memory flag must specify a number!',
        );
      }
    }

    int? optimizationLevel;
    List<String> phases = args.multiOption('phases');
    if (args.wasParsed('phases')) {}
    if (args.option('optimization-level') != null) {
      optimizationLevel = int.tryParse(args.option('optimization-level')!);
      if (optimizationLevel == null) {
        usageException(
          'Error: The --optimization-level flag must specify a number!',
        );
      }
      if (optimizationLevel == 0) {
        if (!args.wasParsed('phases')) {
          // Don't add the opt phase.
          phases.removeLast();
        }
      }
    }

    final generateSourceMap = args.flag('source-maps');
    final enabledExperiments = args.enabledExperiments;
    final standalone = args.flag('standalone');
    final platform = standalone
        ? sdk.wasmStandalonePlatformDill
        : sdk.wasmPlatformDill;
    final dart2wasmCommand = [
      sdk.dartAotRuntime,
      sdk.dart2wasmSnapshot,
      '--platform=$platform',
      if (verbose) '--verbose',
      if (packages != null) '--packages=$packages',
      if (args.flag('print-wasm')) '--print-wasm',
      if (args.flag('print-kernel')) '--print-kernel',
      if (args.flag(enableAssertsOption.flag)) '--${enableAssertsOption.flag}',
      if (!generateSourceMap) '--no-source-maps',
      if (optimizationLevel != null) '--optimization-level=$optimizationLevel',
      if (args.wasParsed('minify'))
        args.flag('minify') ? '--minify' : '--no-minify',
      if (!args.flag('strip-wasm')) '--no-strip-wasm',
      if (args.flag('enable-deferred-loading')) '--enable-deferred-loading',
      if (standalone) '--standalone',
      if (args.option(recordedUsesOption.flag) != null)
        '--recorded-uses=${args.option(recordedUsesOption.flag)}',
      if (depfile != null) '--depfile=$depfile',
      for (final define in defines) '-D$define',
      if (maxPages != null) ...[
        '--import-shared-memory',
        '--shared-memory-max-pages=$maxPages',
      ],
      '--phases=${phases.join(",")}',
      '--wasm-opt=${sdk.wasmOpt}',
      ...enabledExperiments.map((e) => '--enable-experiment=$e'),
      ...extraCompilerOptions,
      sourcePath,
      outputFile,
    ];
    try {
      final exitCode = await runProcess(dart2wasmCommand);
      if (exitCode != 0) return exitCode;
    } catch (e, st) {
      log.stderr('Error: Wasm compilation failed');
      log.stderr(e.toString());
      if (verbose) {
        log.stderr(st.toString());
      }
      return compileErrorExitCode;
    }

    // When running in dry run mode there will not be any file emitted.
    final isDryRun = extraCompilerOptions.any((e) => e.contains('dry-run'));

    if (isDryRun) return 0;

    if (standalone) {
      log.stdout(
        "Generated wasm module '$outputFile'. See "
        'https://github.com/dart-lang/sdk/blob/main/pkg/dart2wasm/docs/standalone.md '
        'for usage instructions.',
      );
      log.stdout(
        'The standalone option is experimental, and used imports may change'
        'across Dart SDK releases.',
      );
    } else {
      final mjsFile = '$outputFileBasename.mjs';
      log.stdout(
        "Generated wasm module '$outputFile', and JS init file '$mjsFile'.",
      );
    }

    return 0;
  }
}

abstract class CompileSubcommandCommand extends DartdevCommand {
  final outputFileOption = Option(
    flag: 'output',
    abbr: 'o',
    help: '''
Write the output to <file name>.
This can be an absolute or relative path.
''',
  );
  final verbosityOption = Option(
    flag: 'verbosity',
    help: '''
Sets the verbosity level of the compilation.
''',
    defaultsTo: Verbosity.defaultValue,
    allowed: Verbosity.allowedValues,
    allowedHelp: Verbosity.allowedValuesHelp,
  );
  final soundNullSafetyOption = Option(
    flag: 'sound-null-safety',
    help: 'DEPRECATED: Respect the nullability of types at runtime.',
    flagDefaultsTo: true,
  );

  /// An example invocation of this command with [arguments].
  ///
  /// Used in the help text of options shared between subcommands, such as
  /// [defineOption] and [packagesOption].
  String exampleInvocation(String arguments) =>
      'dart compile $name $arguments main.dart';

  late final Option defineOption = Option(
    flag: 'define',
    abbr: 'D',
    valueHelp: 'key=value',
    help: '''
Define an environment declaration. To specify multiple declarations, use multiple options or use commas to separate key-value pairs.
For example: ${exampleInvocation('-Da=1,b=2')}''',
  );

  late final Option packagesOption = Option(
    flag: 'packages',
    abbr: 'p',
    valueHelp: 'path',
    help:
        '''Get package locations from the specified file instead of .dart_tool/package_config.json.
<path> can be relative or absolute.
For example: ${exampleInvocation('--packages=/tmp/pkgs.json')}''',
  );

  final Option enableAssertsOption = Option(
    flag: 'enable-asserts',
    help: 'Enable assert statements.',
  );

  final recordedUsesOption = Option(
    flag: 'recorded-uses',
    help: 'Write the recorded uses to <file name>.',
    valueHelp: 'path',
  );

  bool get isAot => false;

  void handleRecordedUses(ArgResults args) {
    if (args.options.contains(recordedUsesOption.flag) &&
        args.wasParsed(recordedUsesOption.flag)) {
      if (!isAot) {
        usageException(
          'The --${recordedUsesOption.flag} option is only supported for AOT compilation.',
        );
      }
      if (!recordUseEnabled(args.enabledExperiments)) {
        usageException(
          'The --${recordedUsesOption.flag} option requires the '
          '--enable-experiment=record-use experiment.',
        );
      }
    }
  }

  CompileSubcommandCommand(
    super.name,
    super.description,
    super.verbose, {
    super.hidden,
  });

  static final supportedTargetPlatforms = <Target>{
    Target.linuxArm,
    Target.linuxArm64,
    Target.linuxRiscv64,
    Target.linuxX64,
  };

  /// Returns target platform for cross compilation.
  ///
  /// If cross compilation is not needed, returns null.
  Target? crossCompilationTarget(ArgResults args) {
    final String? targetOS = args.option('target-os');
    final String? targetArch = args.option('target-arch');

    if (targetOS == null && targetArch == null) {
      return null;
    }

    // If one of the target options is explicitly specified,
    // resolving full host and target platforms to check for
    // cross compilation.
    final host = Target.current;
    final target = Target.fromArchitectureAndOS(
      targetArch == null
          ? host.architecture
          : Architecture.fromString(targetArch),
      targetOS == null ? host.os : OS.fromString(targetOS),
    );

    // Platforms match, no need to cross compile.
    if (host == target) {
      return null;
    }
    return target;
  }

  /// Resolves the target-specific gen_snapshot and dartaotruntime binaries.
  Future<({String genSnapshot, String? dartAotRuntime})> resolveTargetBinaries(
    Target target, {
    bool includeDartAotRuntime = true,
  }) async {
    String? localGenSnapshot;
    String? localDartAotRuntime;

    final buildRoots = [
      sdk.sdkPath,
      path.dirname(sdk.sdkPath),
    ].where((dir) => File(path.join(dir, 'build.ninja')).existsSync());

    for (final buildRoot in buildRoots) {
      var genSnapshotName =
          'gen_snapshot_product_${target.os.name}_${target.architecture.name}';
      if (Platform.isWindows) {
        genSnapshotName = '$genSnapshotName.exe';
      }
      final genSnapshotPath = path.join(buildRoot, genSnapshotName);
      if (File(genSnapshotPath).existsSync()) {
        localGenSnapshot = genSnapshotPath;
      }

      var dartAotRuntimeName =
          'dartaotruntime_product_${target.os.name}_${target.architecture.name}';
      if (target.os == OS.windows) {
        dartAotRuntimeName = '$dartAotRuntimeName.exe';
      }
      final dartAotRuntimePath = path.join(buildRoot, dartAotRuntimeName);
      if (File(dartAotRuntimePath).existsSync()) {
        localDartAotRuntime = dartAotRuntimePath;
      }

      if (localGenSnapshot != null) {
        break;
      }
    }

    if (localGenSnapshot != null &&
        (!includeDartAotRuntime || localDartAotRuntime != null)) {
      return (
        genSnapshot: localGenSnapshot,
        dartAotRuntime: localDartAotRuntime,
      );
    }

    var cacheDir = getDartStorageDirectory();
    if (cacheDir != null) {
      cacheDir = Directory(path.join(cacheDir.path, 'dartdev', 'sdk_cache'));
    } else {
      cacheDir = Directory.systemTemp.createTempSync();
      log.stdout(
        'Cannot get dart storage directory. '
        'Using temp dir ${cacheDir.path}',
      );
    }
    final httpClient = http.Client();
    try {
      final cache = SdkCache(
        directory: cacheDir.path,
        verbose: verbose,
        httpClient: httpClient,
      );
      ArchiveFolder? archiveFolder;
      Future<ArchiveFolder> getArchiveFolder() async {
        return archiveFolder ??= await cache.resolveVersion(
          version: Runtime.runtime.version,
          revision: sdk.revision ?? '',
          channelName: Runtime.runtime.channel ?? 'unknown',
        );
      }

      final genSnapshotBinary =
          localGenSnapshot ??
          await cache.ensureGenSnapshot(
            archiveFolder: await getArchiveFolder(),
            target: target,
          );
      final dartAotRuntimeBinary = !includeDartAotRuntime
          ? null
          : localDartAotRuntime ??
                await cache.ensureDartAotRuntime(
                  archiveFolder: await getArchiveFolder(),
                  target: target,
                );
      return (
        genSnapshot: genSnapshotBinary,
        dartAotRuntime: dartAotRuntimeBinary,
      );
    } finally {
      httpClient.close();
    }
  }
}

class CompileCommand extends DartdevCommand {
  static const String cmdName = 'compile';

  CompileCommand({
    bool verbose = false,
    bool nativeAssetsExperimentEnabled = false,
  }) : super(cmdName, 'Compile Dart to various formats.', verbose) {
    addSubcommand(CompileJSCommand(verbose: verbose));
    addSubcommand(CompileDDCCommand(verbose: verbose));
    addSubcommand(CompileJitSnapshotCommand(verbose: verbose));
    addSubcommand(CompileKernelSnapshotCommand(verbose: verbose));
    addSubcommand(
      CompileNativeCommand(
        commandName: CompileNativeCommand.exeCmdName,
        help: 'to a self-contained executable.',
        format: Kind.exe,
        verbose: verbose,
        nativeAssetsExperimentEnabled: nativeAssetsExperimentEnabled,
      ),
    );
    addSubcommand(
      CompileNativeCommand(
        commandName: CompileNativeCommand.aotSnapshotCmdName,
        help:
            'to an AOT snapshot.\n'
            'To run the snapshot use: dartaotruntime <AOT snapshot file>',
        format: Kind.aot,
        verbose: verbose,
        nativeAssetsExperimentEnabled: nativeAssetsExperimentEnabled,
      ),
    );
    addSubcommand(CompileWasmCommand(verbose: verbose));
  }

  @override
  CommandCategory get commandCategory => CommandCategory.project;
}
