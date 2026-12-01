// Copyright (c) 2025, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as path;

/// The compiled kernel version of the analysis server that should be used
/// for integration tests when running from source or with VM flags. Set by
/// [_compileTemporaryServerSnapshot].
String? _compiledKernelServerPath;

/// The path of the `pkg/analysis_server` folder, resolved using the active
/// `package_config.json`.
String get analysisServerPackagePath {
  // Locate the root of the analysis server package without using
  // `Platform.script` as it fails when run through the `dart test`.
  // https://github.com/dart-lang/test/issues/110
  var serverLibUri = Isolate.resolvePackageUriSync(
    Uri.parse('package:analysis_server/'),
  );
  return path.normalize(path.join(serverLibUri!.toFilePath(), '..'));
}

/// The path of the `package_config.json` file in the root of the SDK,
/// computed by resolving the path to `pkg:analysis_server`.
String get sdkPackageConfigPath {
  return path.normalize(
    path.join(sdkRootPath, '.dart_tool', 'package_config.json'),
  );
}

/// The path the SDK, computed as the parent of the `pkg/analysis_server`
/// folder, resolved using the active `package_config.json`.
String get sdkRootPath {
  return path.normalize(path.join(analysisServerPackagePath, '..', '..'));
}

/// Compiles a temporary kernel snapshot for the analysis server into a
/// temporary file and returns the full path.
///
/// Subsequent calls return the cached path.
Future<String> _compileTemporaryServerSnapshot(SdkPath dartSdkPath) async {
  if (_compiledKernelServerPath case var compiledKernelServerPath?) {
    return compiledKernelServerPath;
  }

  var dartBinary = dartSdkPath.executableFilePath;
  if (!File(dartBinary).existsSync()) {
    dartBinary = Platform.resolvedExecutable;
  }
  var tempSnapshotDirectory = Directory.systemTemp.createTempSync(
    'analysisServer_test_integration_compiledServer',
  );
  var tempSnapshotFilePath = path.join(
    tempSnapshotDirectory.path,
    'analysis_server.dill',
  );
  var sourcePath = path.join(analysisServerPackagePath, 'bin', 'server.dart');
  var result = await Process.run(dartBinary, [
    'compile',
    'kernel',
    sourcePath,
    '-o',
    tempSnapshotFilePath,
  ]);
  if (result.exitCode != 0) {
    throw 'Failed to compile analysis server:\n'
        'Exit code: ${result.exitCode}\n'
        'stdout: ${result.stdout}\n'
        'stderr: ${result.stderr}\n';
  }
  return _compiledKernelServerPath = path.normalize(tempSnapshotFilePath);
}

/// A path to a Dart SDK directory.
extension type SdkPath(String _path) implements String {
  /// The path to the `dartaotruntime` executable in this SDK.
  String get executableAotRuntimePath {
    var name = Platform.isWindows ? 'dartaotruntime.exe' : 'dartaotruntime';
    return _binPath(name);
  }

  /// The path to the `dart` executable in this SDK.
  String get executableFilePath {
    var name = Platform.isWindows ? 'dart.exe' : 'dart';
    return _binPath(name);
  }

  /// The path to the `dartvm` executable in this SDK.
  String get executableVmFilePath {
    var name = Platform.isWindows ? 'dartvm.exe' : 'dartvm';
    return _binPath(name);
  }

  /// The path to the `analysis_server_aot.dart.snapshot` in this SDK.
  String get serverSnapshotPath =>
      _snapshotPath('analysis_server_aot.dart.snapshot');

  /// The path to the `dart_runtime_service_vm.dart.snapshot` in this SDK.
  String get vmServiceSnapshotPath =>
      _snapshotPath('dart_runtime_service_vm.dart.snapshot');

  /// Compiles the analysis server to a kernel snapshot when needed, or returns
  /// the assumed path of a pre-compiled snapshot.
  ///
  /// When `TEST_SERVER_SNAPSHOT` is `'false'`, or when it is unset, `''`, or
  /// `'true'` and [useKernel] is `true`, compiles (and caches) a temporary
  /// kernel snapshot from source. Otherwise, no compilation is performed and
  /// the method assumes a pre-compiled location: either this SDK's
  /// [serverSnapshotPath] or the custom path given in `TEST_SERVER_SNAPSHOT`.
  ///
  /// Returns both the path and whether it is an AOT snapshot (requiring
  /// `dartaotruntime` instead of `dart`).
  Future<({String path, bool isAot})> compileAnalysisServer({
    bool useKernel = false,
  }) async {
    // The 'TEST_SERVER_SNAPSHOT' env variable can either be:
    //
    //  * Unset or 'true', in which case the tests run from the SDK compiled AOT
    //    snapshot (or a temporary kernel snapshot if [useKernel] is true).
    //  * The string 'false' which will cause the server to be compiled to kernel
    //    from source. This is a simple way to run from source using the test_all
    //    file that runs all tests in a single isolate and will trigger a single
    //    compilation for all integration tests.
    //  * A path to a pre-compiled snapshot.
    //    This allows configuring VS Code to pre-compile the snapshot once and
    //    then use 'dart test' which will run each suite in a separate isolate
    //    without each test/isolate having to compile.
    return switch (Platform.environment['TEST_SERVER_SNAPSHOT']) {
      // Compile on the fly.
      'false' => (
        path: await _compileTemporaryServerSnapshot(this),
        isAot: false,
      ),
      // Default, use the SDK-bundled AOT snapshot unless kernel is needed.
      'true' || '' || null =>
        useKernel
            ? (path: await _compileTemporaryServerSnapshot(this), isAot: false)
            : (path: serverSnapshotPath, isAot: true),
      // Custom path in the env variable.
      String snapshotPath => (
        path: path.normalize(snapshotPath),
        isAot: snapshotPath.endsWith('_aot.dart.snapshot'),
      ),
    };
  }

  String _binPath(String name) => path.normalize(path.join(_path, 'bin', name));

  String _snapshotPath(String name) =>
      path.normalize(path.join(_path, 'bin', 'snapshots', name));
}
