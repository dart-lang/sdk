// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:dartdev/src/core.dart';
import 'package:dartdev/src/native_assets_bundling.dart';
import 'package:dartdev/src/progress.dart';

final _rpathUri = Uri.file('@rpath/');

/// A code asset and the dylib it was copied to.
typedef CodeAssetDylib = ({String assetId, Uri dylib});

/// Sets the install name of each dylib in [dylibs] to its new location, and
/// changes the references to it in the other dylibs to match.
///
/// If [relocatable] is false (`dart run` and `dart test`), a dylib whose
/// header has no room for the new load commands keeps its install name, its
/// references to other code assets are still changed, and a warning is
/// printed unless `dart run` is quiet. Keeping it is safe because the VM and
/// the other code assets load the dylib by its absolute path, so they get the
/// same image. The kept install name stays visible to dyld for the rest of
/// the process, though: a later load of that name gets this image. This still
/// fails if the changed references to other code assets do not fit either.
/// If [relocatable] is true (`dart build cli`), this fails instead.
Future<void> rewriteInstallNames(
  List<CodeAssetDylib> dylibs, {
  required bool relocatable,
}) async {
  final oldToNewInstallNames = <String, String>{};
  final dylibInfos = <_DylibInstallNames>[];

  await Future.wait(
    dylibs.map((info) async {
      final (:assetId, :dylib) = info;
      final newInstallName = relocatable
          ? _rpathUri
                .resolveUri(libOutputDirectoryUri)
                .resolve(dylib.pathSegments.last)
                .toFilePath()
          : dylib.toFilePath();
      final oldInstallName = await _getInstallName(dylib);
      oldToNewInstallNames[oldInstallName] = newInstallName;
      dylibInfos.add((
        assetId: assetId,
        dylib: dylib,
        newInstallName: newInstallName,
        oldInstallName: oldInstallName,
      ));
    }),
  );

  await Future.wait(
    dylibInfos.map((info) async {
      final (:assetId, :dylib, :newInstallName, :oldInstallName) = info;
      final installNameSet = await _setInstallNames(
        dylib,
        newInstallName,
        oldToNewInstallNames,
        keepInstallNameIfItDoesNotFit: !relocatable,
      );
      if (!installNameSet && dartdevLogger.output != ProgressOutput.none) {
        log.stderr(
          'Warning: Code asset "$assetId" keeps its install name '
          '"$oldInstallName", because the header of '
          '${dylib.pathSegments.last} has no room for its new install name '
          'and dependency paths. The asset still loads. Linking the dylib '
          'with -headerpad_max_install_names avoids this.',
        );
      }
      await _codeSignDylib(dylib);
    }),
  );
}

typedef _DylibInstallNames = ({
  String assetId,
  Uri dylib,
  String newInstallName,
  String oldInstallName,
});

Future<String> _getInstallName(Uri dylib) async {
  final otoolResult = await Process.run('otool', ['-D', dylib.toFilePath()]);
  if (otoolResult.exitCode != 0) {
    throw Exception(
      'Failed to get install name for dylib $dylib: ${otoolResult.stderr}',
    );
  }
  final architectureSections = parseOtoolArchitectureSections(
    otoolResult.stdout,
  );
  if (architectureSections.length != 1) {
    throw Exception(
      'Expected a single architecture section in otool output: $otoolResult',
    );
  }
  return architectureSections.values.first.single;
}

/// Sets the install name of [dylib] to [newInstallName], and changes its
/// dependencies with [oldToNewInstallNames].
///
/// If [keepInstallNameIfItDoesNotFit] is true, the header of [dylib] has no
/// room for the new load commands and [dylib] is in a directory without
/// symlinks, only its dependencies are changed.
///
/// Returns whether the install name of [dylib] was set to [newInstallName].
Future<bool> _setInstallNames(
  Uri dylib,
  String newInstallName,
  Map<String, String> oldToNewInstallNames, {
  required bool keepInstallNameIfItDoesNotFit,
}) async {
  final result = await _runInstallNameTool(
    dylib,
    oldToNewInstallNames,
    newInstallName: newInstallName,
  );
  if (result.exitCode == 0) {
    return true;
  }
  final firstStderr = result.stderr as String;
  ProcessResult? retryResult;
  if (keepInstallNameIfItDoesNotFit &&
      firstStderr.contains(_loadCommandsDoNotFit) &&
      // Always true for dartdev's resolved temporary directory. Kept as a
      // guard, as in flutter test, where a dylib replaced under a symlinked
      // directory would load as a second copy.
      await _isInDirectoryWithoutSymlinks(dylib)) {
    retryResult = await _runInstallNameTool(dylib, oldToNewInstallNames);
    if (retryResult.exitCode == 0) {
      return false;
    }
  }
  final keptOutput = retryResult == null
      ? ''
      : '\nAfter keeping the install name:\n${retryResult.stderr}';
  throw Exception(
    'Failed to set install names for dylib $dylib'
    '${retryResult == null ? '' : ', also after keeping its install name'}:\n'
    'id -> $newInstallName\n'
    'dependencies -> $oldToNewInstallNames\n'
    '${firstStderr.trimRight()}$keptOutput',
  );
}

Future<bool> _isInDirectoryWithoutSymlinks(Uri dylib) async {
  final directory = File.fromUri(dylib).parent;
  return await directory.resolveSymbolicLinks() == directory.path;
}

/// Runs `install_name_tool` on [dylib] with a `-change` for each entry of
/// [oldToNewInstallNames], and with `-id` if [newInstallName] is given.
Future<ProcessResult> _runInstallNameTool(
  Uri dylib,
  Map<String, String> oldToNewInstallNames, {
  String? newInstallName,
}) => Process.run('install_name_tool', [
  if (newInstallName != null) ...['-id', newInstallName],
  for (final entry in oldToNewInstallNames.entries) ...[
    '-change',
    entry.key,
    entry.value,
  ],
  dylib.toFilePath(),
]);

/// What `install_name_tool` prints when the header of a dylib has no room for
/// the larger load commands.
///
/// If a later version words this differently, the fallback no longer applies
/// and dartdev fails as before.
const _loadCommandsDoNotFit = 'larger updated load commands do not fit';

Future<void> _codeSignDylib(Uri dylib) async {
  final codesignResult = await Process.run('codesign', [
    '--force',
    '--sign',
    '-',
    dylib.toFilePath(),
  ]);
  if (codesignResult.exitCode != 0) {
    throw Exception(
      'Failed to codesign dylib $dylib: ${codesignResult.stderr}',
    );
  }
}

Map<Architecture?, List<String>> parseOtoolArchitectureSections(String output) {
  // The output of `otool -D`, for example, looks like below. For each
  // architecture, there is a separate section.
  //
  // /build/native_assets/ios/buz.framework/buz (architecture x86_64):
  // @rpath/libbuz.dylib
  // /build/native_assets/ios/buz.framework/buz (architecture arm64):
  // @rpath/libbuz.dylib
  //
  // Some versions of `otool` don't print the architecture name if the
  // binary only has one architecture:
  //
  // /build/native_assets/ios/buz.framework/buz:
  // @rpath/libbuz.dylib

  const Map<String, Architecture> outputArchitectures = <String, Architecture>{
    'arm': Architecture.arm,
    'arm64': Architecture.arm64,
    'x86_64': Architecture.x64,
  };
  final RegExp architectureHeaderPattern = RegExp(
    r'^[^(]+( \(architecture (.+)\))?:$',
  );
  final Iterator<String> lines = output.trim().split('\n').iterator;
  Architecture? currentArchitecture;
  final Map<Architecture?, List<String>> architectureSections =
      <Architecture?, List<String>>{};

  while (lines.moveNext()) {
    final String line = lines.current;
    final Match? architectureHeader = architectureHeaderPattern.firstMatch(
      line,
    );
    if (architectureHeader != null) {
      if (architectureSections.containsKey(null)) {
        throw Exception(
          'Expected a single architecture section in otool output: $output',
        );
      }
      final String? architectureString = architectureHeader[2];
      if (architectureString != null) {
        currentArchitecture = outputArchitectures[architectureString];
        if (currentArchitecture == null) {
          throw Exception(
            'Unknown architecture in otool output: $architectureString',
          );
        }
      }
      architectureSections[currentArchitecture] = <String>[];
      continue;
    } else {
      architectureSections[currentArchitecture]!.add(line.trim());
    }
  }

  return architectureSections;
}

/// Rewrites the include path for an executable on MacOS.
///
/// The directory structure for `dart build cli` is
///
/// ```
/// bundle/
///   bin/
///     <executable>
///   lib/
///     <dylibs>
/// ```
///
/// So, the `bundle/` directory must be added to the include path to allow for
/// loading dylibs.
Future<void> rewriteInstallPath(Uri executable) async {
  final result = await Process.run('install_name_tool', [
    '-add_rpath',
    '@executable_path/..',
    executable.toFilePath(),
  ]);
  if (result.exitCode != 0) {
    throw Exception('Failed to add rpath: ${result.stderr}');
  }

  // Resign after modifying.
  final codesignResult = await Process.run('codesign', [
    '--force',
    '--sign',
    '-',
    executable.toFilePath(),
  ]);
  if (codesignResult.exitCode != 0) {
    throw Exception(
      'Failed to codesign dylib $executable: ${codesignResult.stderr}',
    );
  }
}
