// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:cli_util/cli_util.dart';
import 'package:dart_data_home/dart_data_home.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  test('returns a non-empty string', () {
    final myAppHome = getDartDataHome('my_app');
    expect(myAppHome, isNotEmpty);
  });

  test('has an ancestor folder that exists', () {
    void expectAncestorExists(String path) {
      // We expect that first two segments of the path exist. This is really
      // just a dummy check that some part of the path exists.
      final ancestorPath = p.joinAll(p.split(path).take(2));
      expect(Directory(ancestorPath).existsSync(), isTrue);
    }

    final myAppHome = getDartDataHome('my_app');
    expectAncestorExists(myAppHome);
  });

  test('empty environment throws exception', () async {
    expect(
      () => getDartDataHome('some_app', environment: <String, String>{}),
      throwsA(isA<Exception>()),
    );
  });

  test('matches cli_util BaseDirectories.stateHome', () {
    final environments = <Map<String, String>>[
      if (!Platform.environment.containsKey('DART_DATA_HOME'))
        Platform.environment,
      if (Platform.isWindows) {'LOCALAPPDATA': r'C:\Users\user\AppData\Local'},
      if (Platform.isMacOS) {'HOME': '/Users/user'},
      if (Platform.isLinux) ...[
        {'HOME': '/home/user'},
        {'HOME': '/home/user', 'XDG_STATE_HOME': '/custom/state'},
        {'XDG_STATE_HOME': '/custom/state'},
      ],
    ];

    for (final env in environments) {
      final expected = p.join(
        BaseDirectories('Dart', environment: env).stateHome,
        'my_app',
      );
      expect(getDartDataHome('my_app', environment: env), equals(expected));
    }
  });
}
