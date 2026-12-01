// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:dart_data_home/dart_data_home_node.dart';

void main() {
  verify('win32', {
    'LOCALAPPDATA': 'C:\\Users\\user\\AppData\\Local',
  }, 'C:\\Users\\user\\AppData\\Local\\Dart\\my_app');
  verify('darwin', {
    'HOME': '/Users/user',
  }, '/Users/user/Library/Application Support/Dart/my_app');
  verify('linux', {
    'XDG_STATE_HOME': '/home/user/.local/state',
  }, '/home/user/.local/state/Dart/my_app');

  // Test without XDG_STATE_HOME (defaults to ~/.local/state)
  verify('linux', {
    'HOME': '/home/user',
  }, '/home/user/.local/state/Dart/my_app');
  verify('linux', {'DART_DATA_HOME': '/custom/path'}, '/custom/path/my_app');

  verifyThrows('win32', {});
  verifyThrows('darwin', {});
  verifyThrows('linux', {});
  print('All JS tests passed!');
}

void verify(String platform, Map<String, String> env, String expected) {
  final process = createMockProcess(platform, env);
  final path = getDartDataHomeNode('my_app', process);
  if (path != expected) {
    throw StateError('$platform failed: expected $expected, got $path');
  }
}

void verifyThrows(String platform, Map<String, String> env) {
  final process = createMockProcess(platform, env);
  try {
    getDartDataHomeNode('my_app', process);
    throw StateError('$platform should have thrown on empty env');
  } on Exception {
    // Expected.
  }
}

JSObject createMockProcess(String platform, Map<String, String> envMap) {
  final env = JSObject();
  envMap.forEach((key, value) {
    env.setProperty(key.toJS, value.toJS);
  });

  return JSObject()
    ..setProperty('platform'.toJS, platform.toJS)
    ..setProperty('env'.toJS, env);
}
