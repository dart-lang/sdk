// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// dart2wasmOptions=-O2 --no-minify

import 'package:expect/expect.dart';

void main() {
  Expect.equals('MyCustomClass', MyCustomClass().runtimeType.toString());
}

class MyCustomClass {}
