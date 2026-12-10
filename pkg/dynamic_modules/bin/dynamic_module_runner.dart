// Copyright (c) 2024, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:dynamic_modules/src/runner.dart' show runModuleFromBytes;

/// The environment variable that gives the path of the dynamic module to run.
///
/// If it is set, all command-line arguments are passed to the module. As
/// processes inherit it, a module that runs itself again with
/// Platform.executable, Platform.executableArguments and Platform.script
/// runs the same module, as does an isolate spawned with Isolate.spawnUri of
/// Platform.script. Otherwise, the first command-line argument is the path of
/// the module, and the remaining arguments are passed to it.
const moduleEnvironmentVariable = 'DART_DYNAMIC_MODULE_RUNNER_MODULE';

/// Runs the dynamic module, passing it its command-line arguments and the
/// message of an isolate spawned from the runner.
Future<void> main(List<String> args, Object? message) {
  final modulePath = Platform.environment[moduleEnvironmentVariable];
  final bytes = File(modulePath ?? args[0]).readAsBytesSync();
  return runModuleFromBytes(
    bytes,
    modulePath != null ? args : args.sublist(1),
    message,
  );
}
