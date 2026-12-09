// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:core';
import 'dart:js_interop';

import 'package:_test_circular1/library1.dart';
import 'package:_test_circular2/library2.dart';

@JS('document.body.append')
external void appendToBody(String text);

void main() {
  // For setting breakpoints.
  Timer.periodic(const Duration(seconds: 1), (_) {
    testCircularDependencies();
  });

  appendToBody(concatenate('Program', ' is running!'));
}
