// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:expect/expect.dart';
import 'package:test_runner/src/android.dart';
import 'package:test_runner/src/command.dart';
import 'package:test_runner/src/options.dart';
import 'package:test_runner/src/process_queue.dart';

class FakeAdbDevice extends AdbDevice {
  final List<(String, String)> cachedPushes = [];
  final List<List<String>> adbCommands = [];
  final List<(List<String>, Duration?)> shellCommands = [];
  int waitForBootCompletedCalls = 0;
  int waitForDeviceCalls = 0;

  int Function(List<String> adbArgs)? adbExitCode;
  int Function(List<String> shellArgs)? shellExitCode;

  FakeAdbDevice() : super.withSlice('emulator-5555', 0);

  @override
  Future<void> waitForBootCompleted() async {
    waitForBootCompletedCalls++;
  }

  @override
  Future<void> waitForDevice() async {
    waitForDeviceCalls++;
  }

  @override
  Future<AdbCommandResult> pushCachedData(String local, String remote) async {
    cachedPushes.add((local, remote));
    return AdbCommandResult('adb push $local $remote', '', '', 0, false);
  }

  @override
  Future<AdbCommandResult> runAdbCommand(
    List<String> adbArgs, {
    Duration? timeout,
  }) async {
    adbCommands.add(List.of(adbArgs));
    final exitCode = adbExitCode?.call(adbArgs) ?? 0;
    return AdbCommandResult(
      'adb ${adbArgs.join(' ')}',
      '',
      '',
      exitCode,
      false,
    );
  }

  @override
  Future<AdbCommandResult> runAdbShellCommand(
    List<String> shellArgs, {
    Duration? timeout,
  }) async {
    shellCommands.add((List.of(shellArgs), timeout));
    final exitCode = shellExitCode?.call(shellArgs) ?? 0;
    return AdbCommandResult(
      'adb shell ${shellArgs.join(' ')}',
      '',
      '',
      exitCode,
      false,
    );
  }
}

Future<void> main() async {
  await testAdbDartkCommand();
  await testAdbPrecompilationCommand();
  await testNonFinalStepFailureReportsInfraExitCode();
  await testFinalStepFailurePreservesExitCode();
}

Future<void> testAdbDartkCommand() async {
  final tempDir = Directory.systemTemp.createTempSync('adb_dartk_test_');
  try {
    final kernelFile = '${tempDir.path}${Platform.pathSeparator}out.dill';
    File(kernelFile).writeAsStringSync('kernel');
    final certFile = File(
      '${tempDir.path}${Platform.pathSeparator}certificates'
      '${Platform.pathSeparator}mldsa65_server_cert.pem',
    );
    certFile.parent.createSync(recursive: true);
    certFile.writeAsStringSync('cert');

    final device = FakeAdbDevice();
    final pool = AdbDevicePool([device]);
    final executor = CommandExecutorImpl(
      OptionsParser().parse(['--no-batch']).first,
      1,
      0,
      adbDevicePool: pool,
    );

    const buildPath = 'out/ReleaseAndroidUBSANX64';
    final command = AdbDartkCommand(
      buildPath,
      '$buildPath/process_test',
      '$buildPath/abstract_socket_test',
      kernelFile,
      ['--enable_asserts', '<deviceTestDir>/out.dill'],
      ['ffi_test_functions'],
    );

    final output = await executor.runCommand(command, 60);
    await executor.cleanup();

    final deviceDir = device.deviceDir;
    final deviceTestDir = '$deviceDir/test';

    Expect.equals(0, output.exitCode);
    Expect.isFalse(output.hasTimedOut);
    Expect.equals(1, device.waitForBootCompletedCalls);
    Expect.equals(1, device.waitForDeviceCalls);

    Expect.listEquals([
      (
        './third_party/android_tools/ndk/toolchains/llvm/prebuilt/'
            'linux-x86_64/lib/clang/19/lib/linux/'
            'libclang_rt.ubsan_standalone-x86_64-android.so',
        '$deviceDir/libclang_rt.ubsan_standalone-x86_64-android.so',
      ),
      ('$buildPath/dartvm', '$deviceDir/dartvm'),
      ('$buildPath/dartvm.sym', '$deviceDir/dartvm.sym'),
      ('$buildPath/process_test', '$deviceDir/process_test'),
      ('$buildPath/abstract_socket_test', '$deviceDir/abstract_socket_test'),
    ], device.cachedPushes);

    Expect.listEquals([
      'push',
      '$buildPath/libffi_test_functions.so',
      '$deviceTestDir/libffi_test_functions.so',
    ], device.adbCommands.first);

    Expect.setEquals({
      'push|${tempDir.path}/out.dill|$deviceTestDir/out.dill',
      'push|${tempDir.path}/certificates|$deviceTestDir/certificates',
    }, device.adbCommands.skip(1).map((args) => args.join('|')).toSet());

    Expect.equals(4, device.shellCommands.length);
    Expect.listEquals(['rm', '-Rf', deviceTestDir], device.shellCommands[0].$1);
    Expect.listEquals([
      'mkdir',
      '-p',
      deviceTestDir,
    ], device.shellCommands[1].$1);
    Expect.listEquals([
      'chmod',
      '777',
      '$deviceDir/dartvm $deviceDir/process_test '
          '$deviceDir/abstract_socket_test',
    ], device.shellCommands[2].$1);
    Expect.listEquals([
      'export LD_LIBRARY_PATH=\$LD_LIBRARY_PATH:$deviceTestDir:$deviceDir;'
          'export TEST_COMPILATION_DIR=$deviceTestDir;'
          '$deviceDir/dartvm',
      '--android-log-to-stderr',
      '--enable_asserts',
      '$deviceTestDir/out.dill',
    ], device.shellCommands[3].$1);
    Expect.equals(const Duration(seconds: 60), device.shellCommands[3].$2);

    // Device should be released back into the pool.
    Expect.identical(device, await pool.acquireDevice());
  } finally {
    tempDir.deleteSync(recursive: true);
  }
}

Future<void> testAdbPrecompilationCommand() async {
  final tempDir = Directory.systemTemp.createTempSync('adb_aot_test_');
  try {
    File(
      '${tempDir.path}${Platform.pathSeparator}out.aotsnapshot',
    ).writeAsStringSync('snapshot');
    final certFile = File(
      '${tempDir.path}${Platform.pathSeparator}certificates'
      '${Platform.pathSeparator}mldsa65_server_cert.pem',
    );
    certFile.parent.createSync(recursive: true);
    certFile.writeAsStringSync('cert');

    final device = FakeAdbDevice();
    final executor = CommandExecutorImpl(
      OptionsParser().parse(['--no-batch']).first,
      1,
      0,
      adbDevicePool: AdbDevicePool([device]),
    );

    const buildPath = 'out/ReleaseAndroidX64';
    final command = AdbPrecompilationCommand(
      buildPath,
      '$buildPath/process_test',
      '$buildPath/abstract_socket_test',
      tempDir.path,
      ['<deviceTestDir>/out.aotsnapshot'],
      true,
      const [],
    );

    final output = await executor.runCommand(command, 45);
    await executor.cleanup();

    final deviceDir = device.deviceDir;
    final deviceTestDir = '$deviceDir/test';

    Expect.equals(0, output.exitCode);
    Expect.listEquals([
      ('$buildPath/exe.stripped/dartaotruntime', '$deviceDir/dartaotruntime'),
      ('$buildPath/dartaotruntime.sym', '$deviceDir/dartaotruntime.sym'),
      ('$buildPath/process_test', '$deviceDir/process_test'),
      ('$buildPath/abstract_socket_test', '$deviceDir/abstract_socket_test'),
    ], device.cachedPushes);

    Expect.setEquals({
      'push|${tempDir.path}/out.aotsnapshot|$deviceTestDir/out.aotsnapshot',
      'push|${tempDir.path}/certificates|$deviceTestDir/certificates',
    }, device.adbCommands.map((args) => args.join('|')).toSet());

    Expect.listEquals([
      'chmod',
      '777',
      '$deviceDir/dartaotruntime $deviceDir/process_test '
          '$deviceDir/abstract_socket_test',
    ], device.shellCommands[2].$1);
    Expect.listEquals([
      'export LD_LIBRARY_PATH=\$LD_LIBRARY_PATH:$deviceTestDir:$deviceDir;'
          'export TEST_COMPILATION_DIR=$deviceTestDir;'
          '$deviceDir/dartaotruntime',
      '--android-log-to-stderr',
      '$deviceTestDir/out.aotsnapshot',
    ], device.shellCommands[3].$1);
    Expect.equals(const Duration(seconds: 45), device.shellCommands[3].$2);
  } finally {
    tempDir.deleteSync(recursive: true);
  }
}

Future<void> testNonFinalStepFailureReportsInfraExitCode() async {
  final tempDir = Directory.systemTemp.createTempSync('adb_infra_fail_test_');
  try {
    final kernelFile = '${tempDir.path}${Platform.pathSeparator}out.dill';
    File(kernelFile).writeAsStringSync('kernel');

    for (final command in <AdbCommand>[
      AdbDartkCommand(
        'out/ReleaseAndroidX64',
        'out/ReleaseAndroidX64/process_test',
        'out/ReleaseAndroidX64/abstract_socket_test',
        kernelFile,
        ['<deviceTestDir>/out.dill'],
        const [],
      ),
      AdbPrecompilationCommand(
        'out/ReleaseAndroidX64',
        'out/ReleaseAndroidX64/process_test',
        'out/ReleaseAndroidX64/abstract_socket_test',
        tempDir.path,
        ['<deviceTestDir>/out.aotsnapshot'],
        true,
        const [],
      ),
    ]) {
      final device = FakeAdbDevice()..adbExitCode = (_) => 1;
      final executor = CommandExecutorImpl(
        OptionsParser().parse(['--no-batch']).first,
        1,
        0,
        adbDevicePool: AdbDevicePool([device]),
      );

      final output = await executor.runCommand(command, 30);
      await executor.cleanup();

      Expect.equals(10, output.exitCode);
      // Stopped after adb push failure; final test shell command never ran.
      Expect.equals(3, device.shellCommands.length);
    }
  } finally {
    tempDir.deleteSync(recursive: true);
  }
}

Future<void> testFinalStepFailurePreservesExitCode() async {
  final tempDir = Directory.systemTemp.createTempSync('adb_test_fail_test_');
  try {
    final kernelFile = '${tempDir.path}${Platform.pathSeparator}out.dill';
    File(kernelFile).writeAsStringSync('kernel');

    for (final command in <AdbCommand>[
      AdbDartkCommand(
        'out/ReleaseAndroidX64',
        'out/ReleaseAndroidX64/process_test',
        'out/ReleaseAndroidX64/abstract_socket_test',
        kernelFile,
        ['<deviceTestDir>/out.dill'],
        const [],
      ),
      AdbPrecompilationCommand(
        'out/ReleaseAndroidX64',
        'out/ReleaseAndroidX64/process_test',
        'out/ReleaseAndroidX64/abstract_socket_test',
        tempDir.path,
        ['<deviceTestDir>/out.aotsnapshot'],
        true,
        const [],
      ),
    ]) {
      final device = FakeAdbDevice()
        ..shellExitCode = (args) =>
            args.contains('--android-log-to-stderr') ? 255 : 0;
      final executor = CommandExecutorImpl(
        OptionsParser().parse(['--no-batch']).first,
        1,
        0,
        adbDevicePool: AdbDevicePool([device]),
      );

      final output = await executor.runCommand(command, 30);
      await executor.cleanup();

      Expect.equals(255, output.exitCode);
    }
  } finally {
    tempDir.deleteSync(recursive: true);
  }
}
