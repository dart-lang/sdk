// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:io';

import 'command.dart';

// Runs tests on a fuchsia emulator with chromium maintained test-scripts and
// CFv2 targets.
class FuchsiaEmulator {
  static const String withEnv = "./build/fuchsia/with_envs.py";

  final Map<String, String> envs = <String, String>{};
  Directory? daemonIsolateDir;
  Process? publisher;

  // Publishes the packages to the Fuchsia environment.
  Future<void> publishPackage(String buildDir, String mode, String arch) async {
    if (arch == "x64c") arch = "x64";
    if (arch == "arm64c") arch = "arm64";
    assert(daemonIsolateDir == null);
    daemonIsolateDir = Directory.systemTemp.createTempSync();
    envs["FFX_ISOLATE_DIR"] = daemonIsolateDir!.path;
    envs["QEMU_LD_PREFIX"] = "/usr/x86_64-linux-gnu";
    envs["FUCHSIA_ORCHESTRATE_CONFIG"] = File(
      arch == "arm64"
          ? "build/fuchsia/orchestrate_x64_arm64.json"
          : "build/fuchsia/orchestrate_x64.json",
    ).absolute.path;

    assert(publisher == null);
    publisher = await Process.start(
      withEnv,
      [
        "./build/fuchsia/test_env.py",
        "--out-dir=$buildDir/gen/dart_test",
        "--packages=dart_test.far",
        "--logs-dir=${daemonIsolateDir!.path}",
        "--orchestrate",
      ],
      environment: envs,
      mode: ProcessStartMode.inheritStdio,
    );
    while (!await File(
          "${daemonIsolateDir!.path}/test_env_setup.${publisher!.pid}.pid",
        ).exists() &&
        await _isProcessRunning(publisher!, 1000)) {}
    // TODO(38752): Should return a value to indicate the failure of the
    // enviornment setup.
    if (await _isProcessRunning(publisher!, 1)) {
      print("+ ffx daemon running on $daemonIsolateDir should be ready now.");
    } else {
      print("+ environment setup failure.");
    }
  }

  // Returns a command to execute a set of tests against the running Fuchsia
  // environment.
  VMCommand getTestCommand(
    String buildDir,
    String mode,
    String arch,
    String component,
    List<String> arguments,
    Map<String, String> environmentOverrides,
  ) {
    final env = Map<String, String>.from(environmentOverrides)..addAll(envs);
    return VMCommand(withEnv, [
      "./third_party/fuchsia/test_scripts/test/run_executable_test.py",
      "--mypid=${publisher!.pid}",
      "--test-name=fuchsia-pkg://fuchsia.com/dart_test#meta/$component",
      // VmexResource not available in default hermetic realm
      // TODO(38752): Setup a Dart test realm.
      "--test-realm=/core/testing/system-tests",
      "--out-dir=$buildDir/gen/dart_test",
      "--package-deps=dart_test.far",
      ...arguments,
    ], env);
  }

  // Tears down the Fuchsia environment.
  Future<void> stop(bool verbose) async {
    try {
      if (publisher != null) {
        try {
          if (verbose && daemonIsolateDir != null) {
            // Get the logs before they're deleted.
            final logDump = await Process.start(
              withEnv,
              ["third_party/fuchsia/sdk/linux/tools/x64/ffx", "log", "dump"],
              environment: {"FFX_ISOLATE_DIR": daemonIsolateDir!.path},
              mode: ProcessStartMode.inheritStdio,
            );
            await logDump.exitCode;
          }
        } finally {
          publisher!.kill();
          await publisher!.exitCode;
          publisher = null;
        }
      }
    } finally {
      if (daemonIsolateDir != null) {
        if (daemonIsolateDir!.existsSync()) {
          daemonIsolateDir!.deleteSync(recursive: true);
        }
        daemonIsolateDir = null;
      }
    }
  }

  Future<bool> _isProcessRunning(Process proc, int waitMs) async {
    try {
      await proc.exitCode.timeout(Duration(milliseconds: waitMs));
      return false;
    } on TimeoutException {
      return true;
    }
  }

  static final FuchsiaEmulator _instance = _create();

  static FuchsiaEmulator _create() {
    return FuchsiaEmulator();
  }

  static FuchsiaEmulator instance() {
    return _instance;
  }
}
