// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// VMOptions=--enable-asserts
// VMOptions=--no-enable-asserts

// Regression test for https://github.com/dart-lang/sdk/issues/65235.
// Verifies that canonical `const Map` / `const Set` literals and
// non-canonical `_ConstMap` instances sent across `Isolate.spawnUri`
// initialize their hash mask properly in both assert and non-assert modes.

import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:expect/async_helper.dart';
import 'package:expect/expect.dart';

const _constMap = <String, int>{
  'k0': 0,
  'k1': 1,
  'k2': 2,
  'k3': 3,
  'k4': 4,
  'k5': 5,
};

const _constSet = <String>{'s0', 's1', 's2', 's3', 's4'};

const _childSource = '''
import 'dart:isolate';

import 'package:expect/expect.dart';

void main(List<String> args, Object? message) {
  final payload = message as List<Object?>;
  final replyPort = payload[0] as SendPort;
  final constMap = payload[1] as Map<String, int>;
  final constSet = payload[2] as Set<String>;
  final headerParams = payload[3] as Map<String, String?>;

  Expect.isTrue(constMap.containsKey('k5'));
  Expect.equals(5, constMap['k5']);
  Expect.isFalse(constMap.containsKey('missing'));
  Expect.isNull(constMap['missing']);

  Expect.isTrue(constSet.contains('s4'));
  Expect.equals('s4', constSet.lookup('s4'));
  Expect.isFalse(constSet.contains('missing'));
  Expect.isNull(constSet.lookup('missing'));

  Expect.isTrue(headerParams.containsKey('charset'));
  Expect.equals('utf-8', headerParams['charset']);
  Expect.isFalse(headerParams.containsKey('missing'));
  Expect.isNull(headerParams['missing']);

  replyPort.send('done');
}
''';

Future<void> main() async {
  asyncStart();
  final completer = Completer<Object?>();
  final receivePort = RawReceivePort(completer.complete);
  final errorPort = RawReceivePort((Object? error) {
    if (!completer.isCompleted) {
      completer.completeError(error ?? 'Unknown isolate error');
    }
  });

  // `HeaderValue.parameters` is backed by a non-canonical `_ConstMap` created
  // via `createConstMapFromMapOfDeeplyImmutables`, exercising the
  // non-canonical `kConstMapCid` deserialization path.
  final headerParams = HeaderValue('text/plain', <String, String?>{
    'charset': 'utf-8',
  }).parameters;

  try {
    await Isolate.spawnUri(
      Uri.dataFromString(_childSource, mimeType: 'application/dart'),
      const <String>[],
      <Object?>[receivePort.sendPort, _constMap, _constSet, headerParams],
      onError: errorPort.sendPort,
    );
    Expect.equals('done', await completer.future);
  } finally {
    receivePort.close();
    errorPort.close();
  }
  asyncEnd();
}
