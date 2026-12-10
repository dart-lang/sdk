// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:typed_data' show Uint8List;
import 'dart:_internal' as internal;

/// Loads a dynamic module from [bytes] and runs it like the main library of a
/// program: if its entry point accepts a parameter, it is passed [arguments],
/// and if it accepts a second parameter, it is passed [message], as for the
/// main function of an isolate spawned with a message.
///
/// Only used by the dynamic module runner, which runs tests compiled as
/// dynamic modules on the VM. The public API of this package does not pass
/// arguments to entry points.
Future<Object?> runModuleFromBytes(
  Uint8List bytes,
  List<String> arguments,
  Object? message,
) =>
    // runDynamicModule is only declared in the VM's patch of dart:_internal,
    // which the analyzer does not see.
    // ignore: undefined_prefixed_name_read
    internal.runDynamicModule(bytes, arguments, message);
