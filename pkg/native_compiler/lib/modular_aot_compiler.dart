// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:io' as io show exitCode, File, Platform;

import 'package:args/args.dart' show ArgParser, ArgResults;
import 'package:cfg/ir/global_context.dart';
import 'package:front_end/src/api_unstable/vm.dart'
    show
        CompilerOptions,
        InvocationMode,
        CfeDiagnosticMessage,
        Verbosity,
        parseExperimentalArguments,
        parseExperimentalFlags,
        resolveInputUri;
import 'package:kernel/ast.dart' as ast show Component, Library;
import 'package:kernel/binary/ast_from_binary.dart' show BinaryBuilder;
import 'package:kernel/class_hierarchy.dart' show ClassHierarchy;
import 'package:kernel/core_types.dart' show CoreTypes;
import 'package:kernel/library_index.dart' show LibraryIndex;
import 'package:kernel/type_environment.dart' show TypeEnvironment;
import 'package:native_compiler/compilation_set.dart';
import 'package:native_compiler/configuration.dart';
import 'package:path/path.dart' as path;
import 'package:vm/kernel_front_end.dart'
    show
        badUsageExitCode,
        compileTimeErrorExitCode,
        compileToKernel,
        convertToPackageUri,
        createFrontEndFileSystem,
        createFrontEndTarget,
        ErrorDetector,
        ErrorPrinter,
        KernelCompilationArguments,
        parseCommandLineDefines,
        successExitCode,
        writeDepfile;

final ArgParser _argParser = ArgParser(allowTrailingOptions: true)
  ..addOption(
    'platform',
    help: 'Path to vm_platform.dill file',
    defaultsTo: null,
  )
  ..addOption(
    'packages',
    help: 'Path to .dart_tool/package_config.json file',
    defaultsTo: null,
  )
  ..addOption(
    'output',
    abbr: 'o',
    help: 'Path to resulting snapshot file',
    defaultsTo: null,
  )
  ..addOption('depfile', help: 'Path to output Ninja depfile')
  ..addOption(
    'depfile-target',
    help: 'Override the target in the generated depfile',
    hide: true,
  )
  ..addMultiOption(
    'filesystem-root',
    help:
        'A base path for the multi-root virtual file system.'
        ' If multi-root file system is used, the input script and .dart_tool/package_config.json file should be specified using URI.',
  )
  ..addOption(
    'filesystem-scheme',
    help: 'The URI scheme for the multi-root virtual filesystem.',
  )
  ..addOption(
    'target',
    help: 'Target model that determines what core libraries are available',
    allowed: <String>['vm', 'flutter', 'flutter_runner', 'dart_runner'],
    defaultsTo: 'vm',
  )
  ..addOption(
    'target-arch',
    abbr: 'a',
    help: 'Target CPU architecture.',
    allowed: TargetCPU.allowedNames,
    defaultsTo: TargetCPU.defaultName,
  )
  ..addOption(
    'target-os',
    help: 'Target operating system.',
    allowed: TargetOS.allowedNames,
    defaultsTo: TargetOS.defaultName,
  )
  ..addOption(
    'image-format',
    help: 'Image format of the output snapshot.',
    allowed: ImageFormat.allowedNames,
    defaultsTo: ImageFormat.defaultName,
  )
  ..addFlag(
    'compile-platform',
    help: 'Compile core libraries.',
    defaultsTo: false,
  )
  ..addMultiOption(
    'define',
    abbr: 'D',
    help: 'The values for the environment constants (e.g. -Dkey=value).',
  )
  ..addOption(
    'import-dill',
    help: 'Import libraries from existing dill file',
    defaultsTo: null,
  )
  ..addFlag(
    'enable-asserts',
    help: 'Whether asserts will be enabled.',
    defaultsTo: false,
  )
  ..addMultiOption(
    'enable-experiment',
    help: 'Comma separated list of experimental features to enable.',
  )
  ..addFlag(
    'help',
    abbr: 'h',
    negatable: false,
    help: 'Print this help message.',
  )
  ..addOption(
    'print-flow-graph',
    abbr: 'p',
    help: 'Print CFG IR of functions with matching names',
    defaultsTo: null,
  )
  ..addFlag(
    'print-flow-graph-after-every-pass',
    help: 'Print CFG IR after every pass',
    defaultsTo: false,
  )
  ..addFlag(
    'print-register-allocation',
    help: 'Print register allocation when printing final CFG IR',
    defaultsTo: false,
  )
  ..addFlag(
    'track-creation-locations',
    help: 'Run a kernel transformer to track creation locations for widgets.',
    defaultsTo: false,
    aliases: [
      // TODO(http://dartbug.com/63225): Remove this once flutter is migrated
      // to the new flag.
      'track-widget-creation',
    ],
  )
  ..addFlag(
    'use-ast-scopes',
    help: 'Use scopes and captured contexts from AST.',
    defaultsTo: false,
  )
  ..addOption(
    'invocation-modes',
    help: 'Provides information to the front end about how it is invoked.',
    defaultsTo: '',
  )
  ..addOption(
    'verbosity',
    help:
        'Sets the verbosity level used for filtering messages during '
        'compilation.',
    defaultsTo: Verbosity.defaultValue,
  );

final String _usage =
    '''
Usage: modular_aot_compiler --platform vm_platform.dill [--import-dill other.dill] [options] input.dart
Compiles Dart sources to modular snapshot with native code.

Options:
${_argParser.usage}
''';

Future<void> main(List<String> arguments) async {
  io.exitCode = await runCompilerWithCommandLineArguments(arguments);
}

/// Run compiler with given [arguments]
/// and return exit code (0 on success, non-zero on failure).
Future<int> runCompilerWithCommandLineArguments(List<String> arguments) async {
  final ArgResults options = _argParser.parse(arguments);
  final String? platformKernel = options['platform'];
  final bool compilePlatform = options['compile-platform'];

  if (options['help']) {
    print(_usage);
    return successExitCode;
  }

  final String? input = options.rest.singleOrNull;
  if ((input == null && !compilePlatform) || platformKernel == null) {
    print(_usage);
    return badUsageExitCode;
  }

  final String outputFileName =
      options['output'] ??
      "${compilePlatform ? platformKernel : input}.$snapshotExtension";
  final String? packages = options['packages'];
  final String targetName = options['target'];
  final String? fileSystemScheme = options['filesystem-scheme'];
  final String? depfile = options['depfile'];
  final String? depfileTarget = options['depfile-target'];
  final List<String>? fileSystemRoots = options['filesystem-root'];
  final bool enableAsserts = options['enable-asserts'];
  final bool useAstScopes = options['use-ast-scopes'];
  final List<String>? experimentalFlags = options['enable-experiment'];
  final Map<String, String> environmentDefines = {};

  if (!parseCommandLineDefines(options['define'], environmentDefines, _usage)) {
    return badUsageExitCode;
  }

  final String? importDill = options['import-dill'];
  final String messageVerbosity = options['verbosity'];
  final String cfeInvocationModes = options['invocation-modes'];
  final bool trackCreationLocations = options['track-creation-locations'];

  final TargetCPU targetCPU = TargetCPU.fromName(options['target-arch']);
  final TargetOS targetOS = TargetOS.fromName(options['target-os']);
  final ImageFormat imageFormat = ImageFormat.fromName(options['image-format']);

  final String? printFlowGraph = options['print-flow-graph'];
  final bool printFlowGraphAfterEveryPass =
      options['print-flow-graph-after-every-pass'];
  final bool printRegisterAllocation = options['print-register-allocation'];

  final fileSystem = createFrontEndFileSystem(
    fileSystemScheme,
    fileSystemRoots,
  );

  final platformKernelUri = Uri.base.resolveUri(new Uri.file(platformKernel));

  final ast.Component component;
  final List<ast.Library> libraries;
  final CoreTypes coreTypes;
  final ClassHierarchy classHierarchy;
  final Iterable<Uri> compiledSources;

  if (compilePlatform) {
    component = ast.Component();
    final entry = fileSystem.entityForUri(platformKernelUri);
    final bytes = await entry.readAsBytes();
    BinaryBuilder(bytes).readComponent(component);

    libraries = component.libraries;
    coreTypes = CoreTypes(component);
    classHierarchy = ClassHierarchy(component, coreTypes);
    compiledSources = [platformKernelUri];
  } else {
    final Uri? packagesUri = packages != null
        ? resolveInputUri(packages)
        : null;

    final additionalDillModules = <Uri>[];
    if (importDill != null) {
      additionalDillModules.add(Uri.base.resolveUri(new Uri.file(importDill)));
    }

    final verbosity = Verbosity.parseArgument(messageVerbosity);
    final errorPrinter = ErrorPrinter(verbosity, println: print);
    final errorDetector = ErrorDetector(
      previousErrorHandler: errorPrinter.call,
    );

    Uri mainUri = resolveInputUri(input!);
    if (packagesUri != null) {
      mainUri = await convertToPackageUri(fileSystem, mainUri, packagesUri);
    }

    final compilerOptions = CompilerOptions()
      ..sdkSummary = platformKernelUri
      ..fileSystem = fileSystem
      ..additionalDillModules = additionalDillModules
      ..packagesFileUri = packagesUri
      ..explicitExperimentalFlags = parseExperimentalFlags(
        parseExperimentalArguments(experimentalFlags),
        onError: print,
      )
      ..onDiagnostic = (CfeDiagnosticMessage m) {
        errorDetector(m);
      }
      ..embedSourceText = enableAsserts
      ..invocationModes = InvocationMode.parseArguments(cfeInvocationModes)
      ..verbosity = verbosity
      ..target = createFrontEndTarget(
        targetName,
        trackCreationLocations: trackCreationLocations,
        supportMirrors: false,
        isClosureContextLoweringEnabled: useAstScopes,
      );

    if (compilerOptions.target == null) {
      print('Failed to create front-end target $targetName.');
      return badUsageExitCode;
    }

    final results = await compileToKernel(
      KernelCompilationArguments(
        source: mainUri,
        options: compilerOptions,
        requireMain: false,
        includePlatform: false,
        environmentDefines: Map.of(environmentDefines),
        enableAsserts: enableAsserts,
      ),
    );

    errorPrinter.printCompilationMessages();

    if (errorDetector.hasCompilationErrors || results.component == null) {
      return compileTimeErrorExitCode;
    }

    component = results.component!;
    libraries = component.libraries
        .where((lib) => !results.loadedLibraries.contains(lib))
        .toList();
    coreTypes = results.coreTypes!;
    classHierarchy = results.classHierarchy!;
    compiledSources = results.compiledSources!;
  }

  final mainMethod = component.mainMethod;
  final typeEnvironment = TypeEnvironment(coreTypes, classHierarchy);
  final coreLibraries = LibraryIndex.coreLibraries(component);
  final config = DevelopmentCompilerConfiguration(
    targetCPU,
    targetOS,
    imageFormat,
    enableAsserts: enableAsserts,
    compilePlatform: compilePlatform,
    useAstScopes: useAstScopes,
    outputLibraryName: path.basename(outputFileName),
    printFlowGraph: printFlowGraph,
    printFlowGraphAfterEveryPass: printFlowGraphAfterEveryPass,
    printRegisterAllocation: printRegisterAllocation,
  );
  final context = GlobalContext(
    typeEnvironment: typeEnvironment,
    coreLibraries: coreLibraries,
  );
  await GlobalContext.withContext(context, () {
    final compilationSet = CompilationSet(config, libraries, mainMethod);
    compilationSet.compileAllFunctions();
    final sink = io.File(outputFileName).openWrite();
    compilationSet.writeSnapshot(sink);
    return sink.close();
  });

  if (depfile != null) {
    await writeDepfile(
      fileSystem,
      compiledSources,
      depfileTarget ?? outputFileName,
      depfile,
    );
  }

  return successExitCode;
}

String snapshotExtension(String name) {
  if (io.Platform.isLinux || io.Platform.isAndroid || io.Platform.isFuchsia) {
    return ".so";
  }
  if (io.Platform.isMacOS) {
    return ".dylib";
  }
  if (io.Platform.isWindows) {
    return ".dll";
  }
  throw 'Platform is not supported';
}
