// Copyright (c) 2024, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:dynamic_modules/src/runner.dart' show runModuleFromBytes;

/// Runs the dynamic module given as the first command-line argument, passing
/// it the remaining arguments and the message of an isolate spawned from the
/// runner.
Future<void> main(List<String> args, Object? message) {
  final bytes = File(args[0]).readAsBytesSync();
  return runModuleFromBytes(bytes, args.sublist(1), message);
}
