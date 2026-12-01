// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:dartdev/src/sdk.dart';
import 'package:test/test.dart';

void main() {
  group('Sdk', _sdk);
  group('Runtime', _runtime);
}

void _sdk() {
  test('sdkPath', () {
    expectDirectoryExists(Sdk().sdkPath);
  });

  test('dart binary', () {
    expectFileExists(Sdk().dart);
  });

  test('analysis_server snapshot', () {
    expectFileExists(Sdk().analysisServerAotSnapshot);
  });

  test('dds snapshot', () {
    expectFileExists(Sdk().ddsAotSnapshot);
  });

  test('dart2js snapshot', () {
    expectFileExists(Sdk().dart2jsAotSnapshot);
  });
}

void _runtime() {
  test('channel', () {
    final runtime = Runtime.runtime;
    expect(runtime.channel, isNotEmpty);
  });
}

void expectFileExists(String path) {
  expect(File(path).existsSync(), isTrue);
}

void expectDirectoryExists(String path) {
  expect(Directory(path).existsSync(), isTrue);
}
