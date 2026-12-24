// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:expect/expect.dart';
import 'package:test_runner/src/android.dart';
import 'package:test_runner/src/command.dart';
import 'package:test_runner/src/options.dart';
import 'package:test_runner/src/process_queue.dart';
import 'package:test_runner/src/repository.dart';
import 'package:test_runner/src/test_case.dart';
import 'package:test_runner/src/test_suite.dart';

class FakeAdbDevice extends AdbDevice {
  final List<(String, String)> cachedPushes = [];
  final List<List<String>> adbCommands = [];
  final List<(List<String>, Duration?)> shellCommands = [];
  int waitForBootCompletedCalls = 0;
  int waitForDeviceCalls = 0;

  int Function(List<String> adbArgs)? adbExitCode;
  int Function(List<String> shellArgs)? shellExitCode;
  String Function(List<String> shellArgs)? shellStdout;
  bool Function(List<String> shellArgs)? shellTimedOut;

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
    final stdout = shellStdout?.call(shellArgs) ?? '';
    final timedOut = shellTimedOut?.call(shellArgs) ?? false;
    return AdbCommandResult(
      'adb shell ${shellArgs.join(' ')}',
      stdout,
      '',
      exitCode,
      timedOut,
    );
  }
}

Future<void> main() async {
  Repository.uri = Platform.script.resolve('../../..');
  await testAdbDartkCommand();
  await testAdbPrecompilationCommand();
  await testAdbVMUnitTestCommand();
  await testVMTestSuiteLoadAndroidTests();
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
      ['$buildPath/process_test', '$buildPath/abstract_socket_test'],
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

    Expect.equals(3, device.shellCommands.length);
    Expect.listEquals([
      'rm',
      '-Rf',
      deviceTestDir,
      '&&',
      'mkdir',
      '-p',
      deviceTestDir,
    ], device.shellCommands[0].$1);
    Expect.listEquals([
      'chmod',
      '777',
      '$deviceDir/dartvm $deviceDir/process_test '
          '$deviceDir/abstract_socket_test',
    ], device.shellCommands[1].$1);
    Expect.listEquals([
      'export LD_LIBRARY_PATH=\$LD_LIBRARY_PATH:$deviceTestDir:$deviceDir;'
          'export TEST_COMPILATION_DIR=$deviceTestDir;'
          '$deviceDir/dartvm',
      '--android-log-to-stderr',
      '--enable_asserts',
      '$deviceTestDir/out.dill',
    ], device.shellCommands[2].$1);
    Expect.equals(const Duration(seconds: 60), device.shellCommands[2].$2);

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
      ['$buildPath/process_test', '$buildPath/abstract_socket_test'],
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
      'rm',
      '-Rf',
      deviceTestDir,
      '&&',
      'mkdir',
      '-p',
      deviceTestDir,
    ], device.shellCommands[0].$1);
    Expect.listEquals([
      'chmod',
      '777',
      '$deviceDir/dartaotruntime $deviceDir/process_test '
          '$deviceDir/abstract_socket_test',
    ], device.shellCommands[1].$1);
    Expect.listEquals([
      'export LD_LIBRARY_PATH=\$LD_LIBRARY_PATH:$deviceTestDir:$deviceDir;'
          'export TEST_COMPILATION_DIR=$deviceTestDir;'
          '$deviceDir/dartaotruntime',
      '--android-log-to-stderr',
      '$deviceTestDir/out.aotsnapshot',
    ], device.shellCommands[2].$1);
    Expect.equals(const Duration(seconds: 45), device.shellCommands[2].$2);
  } finally {
    tempDir.deleteSync(recursive: true);
  }
}

Future<void> testAdbVMUnitTestCommand() async {
  final device = FakeAdbDevice();
  final pool = AdbDevicePool([device]);
  final executor = CommandExecutorImpl(
    OptionsParser().parse(['--no-batch']).first,
    1,
    0,
    adbDevicePool: pool,
  );

  const buildPath = 'out/ReleaseAndroidUBSANX64';
  final command = AdbVMUnitTestCommand(buildPath, [
    '--dfe=$buildPath/gen/kernel-service.dart.snapshot',
    '--android-log-to-stderr',
    'GetRandomBytes',
  ]);

  final output = await executor.runCommand(command, 30);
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
    ('$buildPath/run_vm_tests', '$deviceDir/run_vm_tests'),
    ('$buildPath/run_vm_tests.sym', '$deviceDir/run_vm_tests.sym'),
  ], device.cachedPushes);

  Expect.isEmpty(device.adbCommands);

  Expect.equals(3, device.shellCommands.length);
  Expect.listEquals([
    'rm',
    '-Rf',
    deviceTestDir,
    '&&',
    'mkdir',
    '-p',
    deviceTestDir,
  ], device.shellCommands[0].$1);
  Expect.listEquals([
    'chmod',
    '777',
    '$deviceDir/run_vm_tests',
  ], device.shellCommands[1].$1);
  // '--dfe=...' must precede '--android-log-to-stderr' for run_vm_tests.
  Expect.listEquals([
    'cd $deviceTestDir;'
        'export TMPDIR=$deviceTestDir;'
        'export LD_LIBRARY_PATH=\$LD_LIBRARY_PATH:$deviceDir;'
        '$deviceDir/run_vm_tests',
    '--dfe=$buildPath/gen/kernel-service.dart.snapshot',
    '--android-log-to-stderr',
    'GetRandomBytes',
  ], device.shellCommands[2].$1);
  Expect.equals(const Duration(seconds: 30), device.shellCommands[2].$2);

  // HWASAN build paths contain 'ASAN' as a substring; ensure only HWASAN
  // runtime is pushed.
  Expect.listEquals(
    [
      (
        './third_party/android_tools/ndk/toolchains/llvm/prebuilt/'
            'linux-x86_64/lib/clang/19/lib/linux/'
            'libclang_rt.hwasan-x86_64-android.so',
        '$deviceDir/libclang_rt.hwasan-x86_64-android.so',
      ),
    ],
    AdbDevice.compilerRTFiles(
      'out/ReleaseAndroidHWASANX64C',
      deviceDir,
    ).toList(),
  );

  Expect.identical(device, await pool.acquireDevice());
}

class _TestVMTestSuite extends VMTestSuite {
  final String _buildDir;

  _TestVMTestSuite(super.configuration, this._buildDir);

  @override
  String get buildDir => _buildDir;
}

Future<void> testVMTestSuiteLoadAndroidTests() async {
  final tempDir = Directory.systemTemp.createTempSync('vm_suite_android_test_');
  try {
    File('${tempDir.path}/run_vm_tests').writeAsStringSync('');
    final configuration = OptionsParser().parse([
      '--system=android',
      '--arch=arm64',
      '--mode=release',
      'vm/cc/',
    ]).first;

    // Successful listing caches tests and allows synchronous findTestCases().
    {
      final device = FakeAdbDevice()
        ..shellStdout = (args) => args.contains('--list')
            ? 'GetRandomBytes Pass\r\n'
                  'Fail0 Fail\r\n'
                  'AdbShellExitCode: 0\r\n'
            : '';
      final pool = AdbDevicePool([device]);
      final suite = _TestVMTestSuite(configuration, tempDir.path);
      await suite.loadAndroidTests(pool);

      final testCases = <TestCase>[];
      suite.findTestCases(testCases.add, {});
      Expect.listEquals([
        'vm/cc/GetRandomBytes',
        'vm/cc/Fail0',
      ], testCases.map((tc) => tc.displayName).toList());
      Expect.isTrue(testCases.first.commands.single is AdbVMUnitTestCommand);
      Expect.equals(
        Duration(seconds: configuration.timeout('vm/cc')),
        device.shellCommands.last.$2,
      );
      Expect.identical(device, await pool.acquireDevice());
    }

    // Timeout while listing must throw and still release device.
    {
      final device = FakeAdbDevice()
        ..shellTimedOut = (args) => args.contains('--list');
      final pool = AdbDevicePool([device]);
      final suite = _TestVMTestSuite(configuration, tempDir.path);
      var threw = false;
      try {
        await suite.loadAndroidTests(pool);
      } catch (e) {
        threw = '$e'.contains('Timed out');
      }
      Expect.isTrue(threw);
      Expect.identical(device, await pool.acquireDevice());
    }

    // Empty test list must fail instead of silently skipping all cc/ tests.
    {
      final device = FakeAdbDevice()
        ..shellStdout = (args) =>
            args.contains('--list') ? 'AdbShellExitCode: 0\r\n' : '';
      final pool = AdbDevicePool([device]);
      final suite = _TestVMTestSuite(configuration, tempDir.path);
      var threw = false;
      try {
        await suite.loadAndroidTests(pool);
      } catch (_) {
        threw = true;
      }
      Expect.isTrue(threw);
      Expect.identical(device, await pool.acquireDevice());
    }

    // Stray stdout lines must throw FormatException and still release device.
    {
      final device = FakeAdbDevice()
        ..shellStdout = (args) => args.contains('--list')
            ? 'WARNING: linker: unexpected line\r\n'
                  'GetRandomBytes Pass\r\n'
                  'AdbShellExitCode: 0\r\n'
            : '';
      final pool = AdbDevicePool([device]);
      final suite = _TestVMTestSuite(configuration, tempDir.path);
      var threwFormat = false;
      try {
        await suite.loadAndroidTests(pool);
      } on FormatException {
        threwFormat = true;
      }
      Expect.isTrue(threwFormat);
      Expect.identical(device, await pool.acquireDevice());
    }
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
        const [
          'out/ReleaseAndroidX64/process_test',
          'out/ReleaseAndroidX64/abstract_socket_test',
        ],
        kernelFile,
        ['<deviceTestDir>/out.dill'],
        const [],
      ),
      AdbPrecompilationCommand(
        'out/ReleaseAndroidX64',
        const [
          'out/ReleaseAndroidX64/process_test',
          'out/ReleaseAndroidX64/abstract_socket_test',
        ],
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
      Expect.equals(2, device.shellCommands.length);
    }

    // Also verify AdbVMUnitTestCommand reports infra exit code 10 on setup
    // failure (e.g. chmod failing before running run_vm_tests).
    final device = FakeAdbDevice()
      ..shellExitCode = (args) => args.first == 'chmod' ? 1 : 0;
    final executor = CommandExecutorImpl(
      OptionsParser().parse(['--no-batch']).first,
      1,
      0,
      adbDevicePool: AdbDevicePool([device]),
    );
    final output = await executor.runCommand(
      AdbVMUnitTestCommand('out/ReleaseAndroidX64', [
        '--dfe=kernel_service.dill',
        '--android-log-to-stderr',
        'GetRandomBytes',
      ]),
      30,
    );
    await executor.cleanup();
    Expect.equals(10, output.exitCode);
    Expect.equals(2, device.shellCommands.length);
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
        const [
          'out/ReleaseAndroidX64/process_test',
          'out/ReleaseAndroidX64/abstract_socket_test',
        ],
        kernelFile,
        ['<deviceTestDir>/out.dill'],
        const [],
      ),
      AdbPrecompilationCommand(
        'out/ReleaseAndroidX64',
        const [
          'out/ReleaseAndroidX64/process_test',
          'out/ReleaseAndroidX64/abstract_socket_test',
        ],
        tempDir.path,
        ['<deviceTestDir>/out.aotsnapshot'],
        true,
        const [],
      ),
      AdbVMUnitTestCommand('out/ReleaseAndroidX64', [
        '--dfe=kernel_service.dill',
        '--android-log-to-stderr',
        'Fail0',
      ]),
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
