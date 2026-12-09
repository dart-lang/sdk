// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// Reads a source map file and prints the debug JSON form of the decoded
/// module, in the same format as the goldens used by `test/golden_test.dart`.
///
/// Usage: `dart pkg/debug_info/tool/dump_json.dart <file.map>`
library;

import 'dart:convert';
import 'dart:io';

import 'package:debug_info/debug_info.dart';

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('Usage: dart dump_json.dart <file.map>');
    exitCode = 64;
    return;
  }

  final mapFile = File(args.single);
  final sourceMap = SourceMap.parseJsonString(mapFile.readAsStringSync());
  print(const JsonEncoder.withIndent('  ').convert(sourceMap.toDebugJson()));
}
