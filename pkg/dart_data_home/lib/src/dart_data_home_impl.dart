// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:path/path.dart' as p;

/// Shared implementation of getDartDataHome.
///
/// This must not depend on `dart:io` so it can be used in JS environments.
String getDartDataHomeInternal({
  required String os,
  required String? Function(String) getEnv,
  required p.Context pathContext,
}) {
  final overridden = getEnv('DART_DATA_HOME');
  if (overridden != null) {
    return overridden;
  }

  // Use 'state', not 'data': Don't synchronize across devices.
  if (os == 'windows') {
    final localAppData = getEnv('LOCALAPPDATA');
    if (localAppData == null || localAppData.isEmpty) {
      throw Exception('LOCALAPPDATA environment variable not set');
    }
    return pathContext.join(localAppData, 'Dart');
  } else if (os == 'macos') {
    final home = getEnv('HOME');
    if (home == null || home.isEmpty) {
      throw Exception('HOME environment variable not set');
    }
    return pathContext.join(home, 'Library', 'Application Support', 'Dart');
  } else {
    final xdgState = getEnv('XDG_STATE_HOME');
    if (xdgState != null && xdgState.isNotEmpty) {
      return pathContext.join(xdgState, 'Dart');
    }
    final home = getEnv('HOME');
    if (home == null || home.isEmpty) {
      throw Exception(
        'Neither XDG_STATE_HOME nor HOME environment variable set',
      );
    }
    return pathContext.join(home, '.local', 'state', 'Dart');
  }
}
